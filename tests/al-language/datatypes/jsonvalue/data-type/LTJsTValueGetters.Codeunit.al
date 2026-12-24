// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonvalue/jsonvalue-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 72502; resource session/res/num/long-numbers.json
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts (AsDecimal of a number with a fraction or an exponent, measured on BC 28.5): the number is held as a double and AsDecimal keeps 15
// digits of it, AsText and WriteTo all of them; a Decimal set from AL keeps its digits. Above 7.92e28 the conversion error is raised.
// BC versions: 29 (27 and 28 by CI)

codeunit 72502 "LT JsT Value Getters"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Blob: Codeunit "Temp Blob";

    [TryFunction]
    local procedure DoGet(V: JsonValue; Kind: Text; var R: Text)
    begin
        case Kind of
            'AsInteger':
                R := Format(V.AsInteger());
            'AsBigInteger':
                R := Format(V.AsBigInteger());
            'AsDecimal':
                R := Format(V.AsDecimal());
            'AsBoolean':
                R := Format(V.AsBoolean());
            'AsDate':
                R := Format(V.AsDate(), 0, 9);
            'AsDateTime':
                R := Format(V.AsDateTime(), 0, 9);
            'AsTime':
                R := Format(V.AsTime(), 0, 9);
            'AsDuration':
                R := Format(V.AsDuration(), 0, 9);
            'AsChar':
                R := Format(V.AsChar());
            'AsText':
                R := V.AsText();
            'AsCode':
                R := V.AsCode();
        end;
    end;

    local procedure Try(V: JsonValue; Kind: Text): Text
    var
        R: Text;
    begin
        if DoGet(V, Kind, R) then
            exit('ok:' + R);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure ValFrom(Json: Text) V: JsonValue
    var
        A: JsonArray;
        T: JsonToken;
    begin
        A.ReadFrom('[' + Json + ']');
        A.Get(0, T);
        V := T.AsValue();
    end;

    [Test]
    procedure NumberGetters()
    var
        V: JsonValue;
    begin
        V := ValFrom('42');
        Observer.Observe('int_asinteger', Try(V, 'AsInteger'));
        Observer.Observe('int_asbiginteger', Try(V, 'AsBigInteger'));
        Observer.Observe('int_asdecimal', Try(V, 'AsDecimal'));
        Observer.Observe('int_astext', Try(V, 'AsText'));
        Observer.Observe('int_ascode', Try(V, 'AsCode'));
        Observer.Observe('int_asboolean', Try(V, 'AsBoolean'));
        V := ValFrom('1.5');
        Observer.Observe('dec_asdecimal', Try(V, 'AsDecimal'));
        Observer.Observe('dec_asinteger', Try(V, 'AsInteger'));
        Observer.Observe('dec_asbiginteger', Try(V, 'AsBigInteger'));
        Observer.Observe('dec_astext', Try(V, 'AsText'));
        V := ValFrom('0');
        Observer.Observe('zero_asboolean', Try(V, 'AsBoolean'));
        V := ValFrom('-7');
        Observer.Observe('neg_asinteger', Try(V, 'AsInteger'));
        V := ValFrom('9223372036854775807');
        Observer.Observe('big_asbiginteger', Try(V, 'AsBigInteger'));
        Observer.Observe('big_asinteger', Try(V, 'AsInteger'));
        Observer.Expect('int_asinteger', 'ok:42');
        Observer.Expect('int_asbiginteger', 'ok:42');
        Observer.Expect('int_asdecimal', 'ok:42');
        Observer.Expect('int_astext', 'ok:42');
        Observer.Expect('int_ascode', 'ok:42');
        Observer.Expect('int_asboolean', 'ok:Yes');
        Observer.Expect('dec_asdecimal', 'ok:1.5');
        Observer.Expect('dec_asinteger', 'ok:2');
        Observer.Expect('dec_asbiginteger', 'ok:2');
        Observer.Expect('dec_astext', 'ok:1.5');
        Observer.Expect('zero_asboolean', 'ok:No');
        Observer.Expect('neg_asinteger', 'ok:-7');
        Observer.Expect('big_asbiginteger', 'ok:9223372036854775807');
        Observer.Expect('big_asinteger', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure NumberRanges()
    var
        V: JsonValue;
    begin
        V := ValFrom('2147483648');
        Observer.Observe('over_int_asbiginteger', Try(V, 'AsBigInteger'));
        Observer.Observe('over_int_asdecimal', Try(V, 'AsDecimal'));
        Observer.Observe('over_int_astext', Try(V, 'AsText'));
        V := ValFrom('-2147483649');
        Observer.Observe('under_int_asbiginteger', Try(V, 'AsBigInteger'));
        V := ValFrom('2147483647');
        Observer.Observe('intmax_asinteger', Try(V, 'AsInteger'));
        V := ValFrom('1e3');
        Observer.Observe('exp_asdecimal', Try(V, 'AsDecimal'));
        Observer.Observe('exp_astext', Try(V, 'AsText'));
        V := ValFrom('1.0');
        Observer.Observe('onepointzero_asdecimal', Try(V, 'AsDecimal'));
        Observer.Observe('onepointzero_astext', Try(V, 'AsText'));
        Observer.Observe('onepointzero_asinteger', Try(V, 'AsInteger'));
        V := ValFrom('123456789012345678901234567890');
        Observer.Observe('huge_astext', Try(V, 'AsText'));
        Observer.Observe('huge_asdecimal', Try(V, 'AsDecimal'));
        V := ValFrom('0.1');
        Observer.Observe('tenth_asdecimal', Try(V, 'AsDecimal'));
        V := ValFrom('0.30000000000000004');
        Observer.Observe('float_noise_asdecimal', Try(V, 'AsDecimal'));
        Observer.Observe('float_noise_astext', Try(V, 'AsText'));
        Observer.Expect('over_int_asbiginteger', 'ok:2147483648');
        Observer.Expect('over_int_asdecimal', 'ok:2,147,483,648');
        Observer.Expect('over_int_astext', 'ok:2147483648');
        Observer.Expect('under_int_asbiginteger', 'ok:-2147483649');
        Observer.Expect('intmax_asinteger', 'ok:2147483647');
        Observer.Expect('exp_asdecimal', 'ok:1,000');
        Observer.Expect('exp_astext', 'ok:1000');
        Observer.Expect('onepointzero_asdecimal', 'ok:1');
        Observer.Expect('onepointzero_astext', 'ok:1');
        Observer.Expect('onepointzero_asinteger', 'ok:1');
        Observer.Expect('huge_astext', 'ok:123456789012345678901234567890');
        Observer.Expect('huge_asdecimal', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion');
        Observer.Expect('tenth_asdecimal', 'ok:0.1');
        Observer.Expect('float_noise_asdecimal', 'ok:0.3');
        Observer.Expect('float_noise_astext', 'ok:0.30000000000000004');
        Observer.Verify();
    end;

    [Test]
    procedure TextGetters()
    var
        V: JsonValue;
    begin
        V := ValFrom('"hello"');
        Observer.Observe('text_astext', Try(V, 'AsText'));
        Observer.Observe('text_ascode', Try(V, 'AsCode'));
        Observer.Observe('text_aschar', Try(V, 'AsChar'));
        Observer.Observe('text_asinteger', Try(V, 'AsInteger'));
        Observer.Observe('text_asdecimal', Try(V, 'AsDecimal'));
        Observer.Observe('text_asboolean', Try(V, 'AsBoolean'));
        Observer.Observe('text_asbiginteger', Try(V, 'AsBigInteger'));
        Observer.Observe('text_asdate', Try(V, 'AsDate'));
        Observer.Observe('text_asdatetime', Try(V, 'AsDateTime'));
        Observer.Observe('text_astime', Try(V, 'AsTime'));
        Observer.Observe('text_asduration', Try(V, 'AsDuration'));
        Observer.Expect('text_astext', 'ok:hello');
        Observer.Expect('text_ascode', 'ok:HELLO');
        Observer.Expect('text_aschar', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Char.|Conversion');
        Observer.Expect('text_asinteger', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Expect('text_asdecimal', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion');
        Observer.Expect('text_asboolean', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Boolean.|Conversion');
        Observer.Expect('text_asbiginteger', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavBigInteger.|Conversion');
        Observer.Expect('text_asdate', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDate.|Conversion');
        Observer.Expect('text_asdatetime', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDateTime.|Conversion');
        Observer.Expect('text_astime', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavTime.|Conversion');
        Observer.Expect('text_asduration', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDuration.|Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure NumericTextGetters()
    var
        V: JsonValue;
    begin
        V := ValFrom('"42"');
        Observer.Observe('numtext_asinteger', Try(V, 'AsInteger'));
        Observer.Observe('numtext_asdecimal', Try(V, 'AsDecimal'));
        V := ValFrom('"true"');
        Observer.Observe('truetext_asboolean', Try(V, 'AsBoolean'));
        V := ValFrom('""');
        Observer.Observe('empty_astext', Try(V, 'AsText'));
        Observer.Observe('empty_ascode', Try(V, 'AsCode'));
        Observer.Observe('empty_aschar', Try(V, 'AsChar'));
        V := ValFrom('"abcdefghijklmnopqrstuvwxyz0123456789"');
        Observer.Observe('long_ascode', Try(V, 'AsCode'));
        Observer.Observe('long_aschar', Try(V, 'AsChar'));
        V := ValFrom('"a"');
        Observer.Observe('single_aschar', Try(V, 'AsChar'));
        Observer.Expect('numtext_asinteger', 'ok:42');
        Observer.Expect('numtext_asdecimal', 'ok:42');
        Observer.Expect('truetext_asboolean', 'ok:Yes');
        Observer.Expect('empty_astext', 'ok:');
        Observer.Expect('empty_ascode', 'ok:');
        Observer.Expect('empty_aschar', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Char.|Conversion');
        Observer.Expect('long_ascode', 'ok:ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789');
        Observer.Expect('long_aschar', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Char.|Conversion');
        Observer.Expect('single_aschar', 'ok:a');
        Observer.Verify();
    end;

    [Test]
    procedure BooleanGetters()
    var
        V: JsonValue;
    begin
        V := ValFrom('true');
        Observer.Observe('true_asboolean', Try(V, 'AsBoolean'));
        Observer.Observe('true_astext', Try(V, 'AsText'));
        Observer.Observe('true_asinteger', Try(V, 'AsInteger'));
        Observer.Observe('true_asdecimal', Try(V, 'AsDecimal'));
        V := ValFrom('false');
        Observer.Observe('false_asboolean', Try(V, 'AsBoolean'));
        Observer.Observe('false_astext', Try(V, 'AsText'));
        Observer.Observe('false_ascode', Try(V, 'AsCode'));
        Observer.Observe('false_asdate', Try(V, 'AsDate'));
        Observer.Expect('true_asboolean', 'ok:Yes');
        Observer.Expect('true_astext', 'ok:true');
        Observer.Expect('true_asinteger', 'ok:1');
        Observer.Expect('true_asdecimal', 'ok:1');
        Observer.Expect('false_asboolean', 'ok:No');
        Observer.Expect('false_astext', 'ok:false');
        Observer.Expect('false_ascode', 'ok:FALSE');
        Observer.Expect('false_asdate', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDate.|Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure NullGetters()
    var
        V: JsonValue;
    begin
        V := ValFrom('null');
        Observer.Observe('isnull', Format(V.IsNull()));
        Observer.Observe('isundefined', Format(V.IsUndefined()));
        Observer.Observe('astext', Try(V, 'AsText'));
        Observer.Observe('ascode', Try(V, 'AsCode'));
        Observer.Observe('asinteger', Try(V, 'AsInteger'));
        Observer.Observe('asbiginteger', Try(V, 'AsBigInteger'));
        Observer.Observe('asdecimal', Try(V, 'AsDecimal'));
        Observer.Observe('asboolean', Try(V, 'AsBoolean'));
        Observer.Observe('asdate', Try(V, 'AsDate'));
        Observer.Observe('asdatetime', Try(V, 'AsDateTime'));
        Observer.Observe('astime', Try(V, 'AsTime'));
        Observer.Observe('asduration', Try(V, 'AsDuration'));
        Observer.Observe('aschar', Try(V, 'AsChar'));
        Observer.Observe('format', Format(V));
        Observer.Expect('isnull', 'Yes');
        Observer.Expect('isundefined', 'No');
        Observer.Expect('astext', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavText.|Conversion');
        Observer.Expect('ascode', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavText.|Conversion');
        Observer.Expect('asinteger', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Expect('asbiginteger', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavBigInteger.|Conversion');
        Observer.Expect('asdecimal', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion');
        Observer.Expect('asboolean', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Boolean.|Conversion');
        Observer.Expect('asdate', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDate.|Conversion');
        Observer.Expect('asdatetime', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDateTime.|Conversion');
        Observer.Expect('astime', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavTime.|Conversion');
        Observer.Expect('asduration', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDuration.|Conversion');
        Observer.Expect('aschar', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Char.|Conversion');
        Observer.Expect('format', 'null');
        Observer.Verify();
    end;

    [Test]
    procedure DateTimeGetters()
    var
        V: JsonValue;
    begin
        V := ValFrom('"2020-02-01"');
        Observer.Observe('isodate_asdate', Try(V, 'AsDate'));
        Observer.Observe('isodate_astext', Try(V, 'AsText'));
        V := ValFrom('"2020-02-01T12:34:56Z"');
        Observer.Observe('isodatetime_asdatetime', Try(V, 'AsDateTime'));
        Observer.Observe('isodatetime_asdate', Try(V, 'AsDate'));
        Observer.Observe('isodatetime_astime', Try(V, 'AsTime'));
        V := ValFrom('"12:34:56"');
        Observer.Observe('isotime_astime', Try(V, 'AsTime'));
        V := ValFrom('"2020-02-01T12:34:56.789"');
        Observer.Observe('isoms_asdatetime', Try(V, 'AsDateTime'));
        V := ValFrom('"2020-02-30"');
        Observer.Observe('baddate_asdate', Try(V, 'AsDate'));
        V := ValFrom('"P1D"');
        Observer.Observe('p1d_asduration', Try(V, 'AsDuration'));
        V := ValFrom('"1.02:03:04"');
        Observer.Observe('dotnet_duration', Try(V, 'AsDuration'));
        V := ValFrom('90000');
        Observer.Observe('num_asduration', Try(V, 'AsDuration'));
        Observer.Observe('num_asdate', Try(V, 'AsDate'));
        Observer.Expect('isodate_asdate', 'ok:2020-02-01');
        Observer.Expect('isodate_astext', 'ok:2020-02-01');
        Observer.Expect('isodatetime_asdatetime', 'ok:2020-02-01T12:34:56Z');
        Observer.Expect('isodatetime_asdate', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDate.|Conversion');
        Observer.Expect('isodatetime_astime', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavTime.|Conversion');
        Observer.Expect('isotime_astime', 'ok:12:34:56');
        Observer.Expect('isoms_asdatetime', 'ok:2020-02-01T12:34:56.789Z');
        Observer.Expect('baddate_asdate', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDate.|Conversion');
        Observer.Expect('p1d_asduration', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDuration.|Conversion');
        Observer.Expect('dotnet_duration', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDuration.|Conversion');
        Observer.Expect('num_asduration', 'ok:P0DT0H1M30.0S');
        Observer.Expect('num_asdate', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDate.|Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure SetValueRoundtrip()
    var
        V: JsonValue;
        D: Date;
        DT: DateTime;
        Tm: Time;
        Dur: Duration;
        Big: BigInteger;
        C: Code[20];
        Ch: Char;
    begin
        D := DMY2Date(5, 6, 2021);
        DT := CreateDateTime(D, 101112T);
        Tm := 101112T;
        Dur := 3600000;
        Evaluate(Big, '5000000000');
        C := 'code1';
        Ch := 66;
        V.SetValue(D);
        Observer.Observe('date_astext', Try(V, 'AsText'));
        Observer.Observe('date_asdate', Try(V, 'AsDate'));
        V.SetValue(DT);
        Observer.Observe('datetime_astext', Try(V, 'AsText'));
        Observer.Observe('datetime_asdatetime', Try(V, 'AsDateTime'));
        V.SetValue(Tm);
        Observer.Observe('time_astext', Try(V, 'AsText'));
        Observer.Observe('time_astime', Try(V, 'AsTime'));
        V.SetValue(Dur);
        Observer.Observe('duration_astext', Try(V, 'AsText'));
        Observer.Observe('duration_asduration', Try(V, 'AsDuration'));
        V.SetValue(Big);
        Observer.Observe('big_astext', Try(V, 'AsText'));
        Observer.Observe('big_asbig', Try(V, 'AsBigInteger'));
        V.SetValue(C);
        Observer.Observe('code_astext', Try(V, 'AsText'));
        Observer.Observe('code_ascode', Try(V, 'AsCode'));
        V.SetValue(Ch);
        Observer.Observe('char_astext', Try(V, 'AsText'));
        Observer.Observe('char_asinteger', Try(V, 'AsInteger'));
        Observer.Expect('date_astext', 'ok:2021-06-05');
        Observer.Expect('date_asdate', 'ok:2021-06-05');
        Observer.Expect('datetime_astext', 'ok:2021-06-05T10:11:12.0000000Z');
        Observer.Expect('datetime_asdatetime', 'ok:2021-06-05T10:11:12Z');
        Observer.Expect('time_astext', 'ok:10:11:12');
        Observer.Expect('time_astime', 'ok:10:11:12');
        Observer.Expect('duration_astext', 'ok:3600000');
        Observer.Expect('duration_asduration', 'ok:P0DT1H0M0.0S');
        Observer.Expect('big_astext', 'ok:5000000000');
        Observer.Expect('big_asbig', 'ok:5000000000');
        Observer.Expect('code_astext', 'ok:CODE1');
        Observer.Expect('code_ascode', 'ok:CODE1');
        Observer.Expect('char_astext', 'ok:66');
        Observer.Expect('char_asinteger', 'ok:66');
        Observer.Verify();
    end;

    // Writer SQ (NP lane 2026-10-28): AsBigInteger, AsByte and AsOption of a JSON string that holds digits (AsInteger of "42" is NumericTextGetters).
    [TryFunction]
    local procedure SqDoGet(V: JsonValue; Kind: Text; var R: Text)
    var
        ByteAsInt: Integer;
    begin
        case Kind of
            'AsBigInteger':
                R := Format(V.AsBigInteger());
            'AsByte':
                begin
                    ByteAsInt := V.AsByte();
                    R := Format(ByteAsInt);
                end;
            'AsOption':
                R := Format(V.AsOption());
            'AsInteger':
                R := Format(V.AsInteger());
        end;
    end;

    local procedure SqTry(V: JsonValue; Kind: Text): Text
    var
        R: Text;
    begin
        if SqDoGet(V, Kind, R) then
            exit('ok:' + R);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure SqRow(Json: Text): Text
    var
        V: JsonValue;
    begin
        V := ValFrom(Json);
        exit('big=' + SqTry(V, 'AsBigInteger') + ' ; byte=' + SqTry(V, 'AsByte') + ' ; option=' + SqTry(V, 'AsOption') + ' ; int=' + SqTry(V, 'AsInteger'));
    end;

    [Test]
    procedure Sq_DigitText_BigIntegerByteOption()
    begin
        Observer.Observe('text 42', SqRow('"42"'));
        Observer.Observe('text 7', SqRow('"7"'));
        Observer.Observe('text 0', SqRow('"0"'));
        Observer.Observe('text -5', SqRow('"-5"'));
        Observer.Observe('text 300', SqRow('"300"'));
        Observer.Observe('text 3000000000', SqRow('"3000000000"'));
        Observer.Observe('text 4.5', SqRow('"4.5"'));
        Observer.Observe('text space 42', SqRow('" 42"'));
        Observer.Expect('text 42', 'big=ok:42 ; byte=ok:42 ; option=ok:42 ; int=ok:42');
        Observer.Expect('text 7', 'big=ok:7 ; byte=ok:7 ; option=ok:7 ; int=ok:7');
        Observer.Expect('text 0', 'big=ok:0 ; byte=ok:0 ; option=ok:0 ; int=ok:0');
        Observer.Expect('text -5', 'big=ok:-5 ; byte=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Byte.|Conversion ; option=ok:-5 ; int=ok:-5');
        Observer.Expect('text 300', 'big=ok:300 ; byte=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Byte.|Conversion ; option=ok:300 ; int=ok:300');
        Observer.Expect('text 3000000000', 'big=ok:3000000000 ; byte=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Byte.|Conversion ; option=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavOption.|Conversion ; int=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Expect('text 4.5', 'big=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavBigInteger.|Conversion ; byte=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Byte.|Conversion ; option=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavOption.|Conversion ; int=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Expect('text space 42', 'big=ok:42 ; byte=ok:42 ; option=ok:42 ; int=ok:42');
        Observer.Verify();
    end;

    // Writer UN (2026-10-29): AsBoolean of JSON texts other than "true" (only "true" and letters are pinned above).
    [Test]
    procedure UN_BooleanTextGetters()
    var
        V: JsonValue;
    begin
        V := ValFrom('"false"');
        Observer.Observe('text false', Try(V, 'AsBoolean'));
        V := ValFrom('"False"');
        Observer.Observe('text False', Try(V, 'AsBoolean'));
        V := ValFrom('"FALSE"');
        Observer.Observe('text FALSE', Try(V, 'AsBoolean'));
        Observer.Expect('text false', 'ok:No');
        Observer.Expect('text False', 'ok:No');
        Observer.Expect('text FALSE', 'ok:No');
        Observer.Verify();
    end;

    [Test]
    procedure UN_BooleanTextGetters_2()
    var
        V: JsonValue;
    begin
        V := ValFrom('"True"');
        Observer.Observe('text True', Try(V, 'AsBoolean'));
        V := ValFrom('"TRUE"');
        Observer.Observe('text TRUE', Try(V, 'AsBoolean'));
        V := ValFrom('"0"');
        Observer.Observe('text 0', Try(V, 'AsBoolean'));
        Observer.Expect('text True', 'ok:Yes');
        Observer.Expect('text TRUE', 'ok:Yes');
        Observer.Expect('text 0', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Boolean.|Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure UN_BooleanTextGetters_3()
    var
        V: JsonValue;
    begin
        V := ValFrom('"1"');
        Observer.Observe('text 1', Try(V, 'AsBoolean'));
        V := ValFrom('"yes"');
        Observer.Observe('text yes', Try(V, 'AsBoolean'));
        V := ValFrom('"Yes"');
        Observer.Observe('text Yes', Try(V, 'AsBoolean'));
        Observer.Expect('text 1', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Boolean.|Conversion');
        Observer.Expect('text yes', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Boolean.|Conversion');
        Observer.Expect('text Yes', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Boolean.|Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure UN_BooleanTextGetters_4()
    var
        V: JsonValue;
    begin
        V := ValFrom('"No"');
        Observer.Observe('text No', Try(V, 'AsBoolean'));
        V := ValFrom('""');
        Observer.Observe('text empty', Try(V, 'AsBoolean'));
        V := ValFrom('" true"');
        Observer.Observe('text space true', Try(V, 'AsBoolean'));
        Observer.Expect('text No', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Boolean.|Conversion');
        Observer.Expect('text empty', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Boolean.|Conversion');
        Observer.Expect('text space true', 'ok:Yes');
        Observer.Verify();
    end;

    [Test]
    procedure UN_BooleanTextGetters_5()
    var
        V: JsonValue;
    begin
        V := ValFrom('"true "');
        Observer.Observe('text true space', Try(V, 'AsBoolean'));
        V := ValFrom('0');
        Observer.Observe('number 0', Try(V, 'AsBoolean'));
        V := ValFrom('1');
        Observer.Observe('number 1', Try(V, 'AsBoolean'));
        Observer.Expect('text true space', 'ok:Yes');
        Observer.Expect('number 0', 'ok:No');
        Observer.Expect('number 1', 'ok:Yes');
        Observer.Verify();
    end;

    [Test]
    procedure UN_BooleanTextGetters_6()
    var
        V: JsonValue;
    begin
        V := ValFrom('false');
        Observer.Observe('bool false', Try(V, 'AsBoolean'));
        Observer.Expect('bool false', 'ok:No');
        Observer.Verify();
    end;

    // Writer Y65 (al-runner issue 6676): the reporter's 'n/a' through every getter (AsByte and AsOption too), and decimal-shaped strings
    // through AsDecimal and AsInteger ("hello" through the other getters is TextGetters, digit strings are Sq_DigitText_BigIntegerByteOption).
    [Test]
    procedure Y65_NotANumberText_EveryGetter()
    var
        V: JsonValue;
    begin
        V := ValFrom('"n/a"');
        Observer.Observe('n/a AsText', Try(V, 'AsText'));
        Observer.Observe('n/a AsCode', Try(V, 'AsCode'));
        Observer.Observe('n/a AsChar', Try(V, 'AsChar'));
        Observer.Observe('n/a AsInteger', Try(V, 'AsInteger'));
        Observer.Observe('n/a AsDecimal', Try(V, 'AsDecimal'));
        Observer.Observe('n/a AsBoolean', Try(V, 'AsBoolean'));
        Observer.Observe('n/a AsDate', Try(V, 'AsDate'));
        Observer.Observe('n/a AsDateTime', Try(V, 'AsDateTime'));
        Observer.Observe('n/a AsTime', Try(V, 'AsTime'));
        Observer.Observe('n/a AsDuration', Try(V, 'AsDuration'));
        Observer.Observe('n/a big byte option int', SqRow('"n/a"'));
        Observer.Expect('n/a AsText', 'ok:n/a');
        Observer.Expect('n/a AsCode', 'ok:N/A');
        Observer.Expect('n/a AsChar', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Char.|Conversion');
        Observer.Expect('n/a AsInteger', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Expect('n/a AsDecimal', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion');
        Observer.Expect('n/a AsBoolean', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Boolean.|Conversion');
        Observer.Expect('n/a AsDate', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDate.|Conversion');
        Observer.Expect('n/a AsDateTime', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDateTime.|Conversion');
        Observer.Expect('n/a AsTime', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavTime.|Conversion');
        Observer.Expect('n/a AsDuration', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDuration.|Conversion');
        Observer.Expect('n/a big byte option int', 'big=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavBigInteger.|Conversion ; byte=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Byte.|Conversion ; option=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavOption.|Conversion ; int=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure Y65_DecimalShapedText_AsDecimal()
    begin
        Observer.Observe('4.5', Y65Num('"4.5"'));
        Observer.Observe('4,5', Y65Num('"4,5"'));
        Observer.Observe('1,000.5', Y65Num('"1,000.5"'));
        Observer.Observe('1e3', Y65Num('"1e3"'));
        Observer.Observe('-0', Y65Num('"-0"'));
        Observer.Observe('+3', Y65Num('"+3"'));
        Observer.Observe('.5', Y65Num('".5"'));
        Observer.Observe('1.5.1', Y65Num('"1.5.1"'));
        Observer.Observe('space 4.5 space', Y65Num('" 4.5 "'));
        Observer.Expect('4.5', 'dec=ok:4.5 ; int=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Expect('4,5', 'dec=ok:45 ; int=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Expect('1,000.5', 'dec=ok:1,000.5 ; int=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Expect('1e3', 'dec=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion ; int=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Expect('-0', 'dec=ok:0 ; int=ok:0');
        Observer.Expect('+3', 'dec=ok:3 ; int=ok:3');
        Observer.Expect('.5', 'dec=ok:0.5 ; int=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Expect('1.5.1', 'dec=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion ; int=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Expect('space 4.5 space', 'dec=ok:4.5 ; int=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure Y65_DecimalShapedText_AsDecimal_2()
    begin
        Observer.Observe('NaN', Y65Num('"NaN"'));
        Observer.Observe('Infinity', Y65Num('"Infinity"'));
        Observer.Observe('0x10', Y65Num('"0x10"'));
        Observer.Observe('1 000', Y65Num('"1 000"'));
        Observer.Observe('empty', Y65Num('""'));
        Observer.Observe('99999999999999999999', Y65Num('"99999999999999999999"'));
        Observer.Expect('NaN', 'dec=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion ; int=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Expect('Infinity', 'dec=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion ; int=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Expect('0x10', 'dec=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion ; int=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Expect('1 000', 'dec=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion ; int=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Expect('empty', 'dec=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion ; int=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Expect('99999999999999999999', 'dec=error:The value of Decimal parameter  is outside of the permitted range. The current value is: 100,000,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.|OutsidePermittedRange ; int=error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.|Conversion');
        Observer.Verify();
    end;

    local procedure Y65Num(Json: Text): Text
    var
        V: JsonValue;
    begin
        V := ValFrom(Json);
        exit('dec=' + Try(V, 'AsDecimal') + ' ; int=' + Try(V, 'AsInteger'));
    end;

    [Test]
    procedure Y65_Reporter_AsDecimalOfTokenValue()
    var
        JObject: JsonObject;
        JToken: JsonToken;
        Value: Decimal;
    begin
        // al-runner issue 6676, the reporter's shape: asserterror around the getter of JsonToken.AsValue().
        JObject.ReadFrom('{"value":"n/a"}');
        JObject.Get('value', JToken);
        asserterror Value := JToken.AsValue().AsDecimal();
        Observer.Observe('error', GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('value', Format(Value));
        Observer.Expect('error', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion');
        Observer.Expect('value', '0');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDecimal_NumberOf16Digits_RoundsTheScaledDouble()
    // A number with a fraction is held as a double. AsDecimal scales it to 15 digits in double arithmetic and rounds that, a
    // tie to the even digit. So the scaled double decides how close to a tie a number is, not its written digits.
    begin
        Observer.Observe('tie_to_even_down', Try(ValFrom('50344427.91558885'), 'AsDecimal'));
        Observer.Observe('tie_to_even_up', Try(ValFrom('508818503.8105135'), 'AsDecimal'));
        Observer.Observe('tie_one_decimal', Try(ValFrom('145092870205490.5'), 'AsDecimal'));
        Observer.Observe('scaled_above_tie', Try(ValFrom('9500898758.083385'), 'AsDecimal'));
        Observer.Observe('scaled_above_tie_2', Try(ValFrom('1096723.298768605'), 'AsDecimal'));
        Observer.Observe('scaled_in_two_steps', Try(ValFrom('731.9873864842385'), 'AsDecimal'));
        Observer.Observe('scaled_in_two_steps_2', Try(ValFrom('936313622754.4446'), 'AsDecimal'));
        Observer.Observe('written_above_tie', Try(ValFrom('4444287374.679255'), 'AsDecimal'));
        Observer.Observe('written_above_tie_2', Try(ValFrom('753.9427061066546'), 'AsDecimal'));
        Observer.Observe('written_below_tie', Try(ValFrom('0.0073205954072047144'), 'AsDecimal'));
        Observer.Expect('tie_to_even_down', 'ok:50,344,427.9155888');
        Observer.Expect('tie_to_even_up', 'ok:508,818,503.810514');
        Observer.Expect('tie_one_decimal', 'ok:145,092,870,205,490');
        Observer.Expect('scaled_above_tie', 'ok:9,500,898,758.08339');
        Observer.Expect('scaled_above_tie_2', 'ok:1,096,723.29876861');
        Observer.Expect('scaled_in_two_steps', 'ok:731.987386484239');
        Observer.Expect('scaled_in_two_steps_2', 'ok:936,313,622,754.444');
        Observer.Expect('written_above_tie', 'ok:4,444,287,374.67925');
        Observer.Expect('written_above_tie_2', 'ok:753.942706106654');
        Observer.Expect('written_below_tie', 'ok:0.00732059540720472');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDecimal_NumberOver15Digits_KeepsFifteen()
    begin
        Observer.Observe('up', Try(ValFrom('0.12345678901234567'), 'AsDecimal'));
        Observer.Observe('down', Try(ValFrom('0.12345678901234321'), 'AsDecimal'));
        Observer.Observe('negative_up', Try(ValFrom('-0.12345678901234567'), 'AsDecimal'));
        Observer.Observe('negative_tie', Try(ValFrom('-50344427.91558885'), 'AsDecimal'));
        Observer.Observe('carry', Try(ValFrom('0.9999999999999999'), 'AsDecimal'));
        Observer.Observe('whole_part_1', Try(ValFrom('1.2345678901234567'), 'AsDecimal'));
        Observer.Observe('whole_part_9', Try(ValFrom('123456789.12345678'), 'AsDecimal'));
        Observer.Observe('whole_part_14', Try(ValFrom('12345678901234.567'), 'AsDecimal'));
        Observer.Observe('whole_part_15', Try(ValFrom('123456789012345.67'), 'AsDecimal'));
        Observer.Observe('whole_part_16', Try(ValFrom('1234567890123456.7'), 'AsDecimal'));
        Observer.Observe('whole_part_17', Try(ValFrom('12345678901234567.8'), 'AsDecimal'));
        Observer.Observe('small', Try(ValFrom('0.00012345678901234567'), 'AsDecimal'));
        Observer.Observe('fifteen_digits', Try(ValFrom('123456789.123456'), 'AsDecimal'));
        Observer.Observe('whole_number_18', Try(ValFrom('123456789012345678'), 'AsDecimal'));
        Observer.Observe('text', Try(ValFrom('"0.12345678901234567"'), 'AsDecimal'));
        Observer.Expect('up', 'ok:0.123456789012346');
        Observer.Expect('down', 'ok:0.123456789012343');
        Observer.Expect('negative_up', 'ok:-0.123456789012346');
        Observer.Expect('negative_tie', 'ok:-50,344,427.9155888');
        Observer.Expect('carry', 'ok:1');
        Observer.Expect('whole_part_1', 'ok:1.23456789012346');
        Observer.Expect('whole_part_9', 'ok:123,456,789.123457');
        Observer.Expect('whole_part_14', 'ok:12,345,678,901,234.6');
        Observer.Expect('whole_part_15', 'ok:123,456,789,012,346');
        Observer.Expect('whole_part_16', 'error:The value of Decimal parameter  is outside of the permitted range. The current value is: 1,234,567,890,123,460. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.|OutsidePermittedRange');
        Observer.Expect('whole_part_17', 'error:The value of Decimal parameter  is outside of the permitted range. The current value is: 12,345,678,901,234,600. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.|OutsidePermittedRange');
        Observer.Expect('small', 'ok:0.000123456789012346');
        Observer.Expect('fifteen_digits', 'ok:123,456,789.123456');
        Observer.Expect('whole_number_18', 'error:The value of Decimal parameter  is outside of the permitted range. The current value is: 123,456,789,012,345,678. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.|OutsidePermittedRange');
        Observer.Expect('text', 'ok:0.12345678901234567');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDecimal_ExponentNumber_KeepsFifteenDigits()
    begin
        Observer.Observe('e-5', Try(ValFrom('0.000012345678901234567'), 'AsDecimal'));
        Observer.Observe('1e-5', Try(ValFrom('1e-5'), 'AsDecimal'));
        Observer.Observe('1.5e-10', Try(ValFrom('1.5e-10'), 'AsDecimal'));
        Observer.Observe('e-10', Try(ValFrom('1.2345678901234567e-10'), 'AsDecimal'));
        Observer.Observe('5e-19', Try(ValFrom('5e-19'), 'AsDecimal'));
        Observer.Observe('4e-19', Try(ValFrom('4e-19'), 'AsDecimal'));
        Observer.Observe('-5e-19', Try(ValFrom('-5e-19'), 'AsDecimal'));
        Observer.Observe('2.5e-18', Try(ValFrom('2.5e-18'), 'AsDecimal'));
        Observer.Observe('-2.5e-18', Try(ValFrom('-2.5e-18'), 'AsDecimal'));
        Observer.Observe('1e-30', Try(ValFrom('1e-30'), 'AsDecimal'));
        Observer.Observe('-0.0', Try(ValFrom('-0.0'), 'AsDecimal'));
        Observer.Expect('e-5', 'ok:0.000012345678901235');
        Observer.Expect('1e-5', 'ok:0.00001');
        Observer.Expect('1.5e-10', 'ok:0.00000000015');
        Observer.Expect('e-10', 'ok:0.000000000123456789');
        Observer.Expect('5e-19', 'ok:0.000000000000000001');
        Observer.Expect('4e-19', 'ok:0');
        Observer.Expect('-5e-19', 'ok:-0.000000000000000001');
        Observer.Expect('2.5e-18', 'ok:0.000000000000000003');
        Observer.Expect('-2.5e-18', 'ok:-0.000000000000000003');
        Observer.Expect('1e-30', 'ok:0');
        Observer.Expect('-0.0', 'ok:0');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDecimal_ExponentNumberAboveTheRange_RangeErrorThenConversionError()
    begin
        Observer.Observe('1e17', Try(ValFrom('1e17'), 'AsDecimal'));
        Observer.Observe('e17', Try(ValFrom('1.2345678901234567e17'), 'AsDecimal'));
        Observer.Observe('1e28', Try(ValFrom('1e28'), 'AsDecimal'));
        Observer.Observe('7.92e28', Try(ValFrom('7.92e28'), 'AsDecimal'));
        Observer.Observe('7.93e28', Try(ValFrom('7.93e28'), 'AsDecimal'));
        Observer.Observe('-7.92e28', Try(ValFrom('-7.92e28'), 'AsDecimal'));
        Observer.Observe('-7.93e28', Try(ValFrom('-7.93e28'), 'AsDecimal'));
        Observer.Observe('1e300', Try(ValFrom('1e300'), 'AsDecimal'));
        Observer.Expect('1e17', 'error:The value of Decimal parameter  is outside of the permitted range. The current value is: 100,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.|OutsidePermittedRange');
        Observer.Expect('e17', 'error:The value of Decimal parameter  is outside of the permitted range. The current value is: 123,456,789,012,346,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.|OutsidePermittedRange');
        Observer.Expect('1e28', 'error:The value of Decimal parameter  is outside of the permitted range. The current value is: 10,000,000,000,000,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.|OutsidePermittedRange');
        Observer.Expect('7.92e28', 'error:The value of Decimal parameter  is outside of the permitted range. The current value is: 79,200,000,000,000,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.|OutsidePermittedRange');
        Observer.Expect('7.93e28', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion');
        Observer.Expect('-7.92e28', 'error:The value of Decimal parameter  is outside of the permitted range. The current value is: -79,200,000,000,000,000,000,000,000,000. The permitted range is: from -999,999,999,999,999.99 to 999,999,999,999,999.99.|OutsidePermittedRange');
        Observer.Expect('-7.93e28', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion');
        Observer.Expect('1e300', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure Json_GetDecimal_NumberOver15Digits_SameByEveryRoute()
    var
        A: JsonArray;
        O: JsonObject;
        Target: JsonObject;
        T: JsonToken;
        V: JsonValue;
        InS: InStream;
        Json: Text;
    begin
        O.ReadFrom('{"d":753.9427061066546,"n":{"d":753.9427061066546}}');
        Observer.Observe('object_getdecimal', Format(O.GetDecimal('d')));
        O.SelectToken('n.d', T);
        Observer.Observe('selecttoken', Format(T.AsValue().AsDecimal()));
        V := T.AsValue();
        Observer.Observe('value_variable', Format(V.AsDecimal()));
        Observer.Observe('value_clone', Format(V.Clone().AsValue().AsDecimal()));
        Target.Add('copy', V);
        Observer.Observe('added_value', Format(Target.GetDecimal('copy')));
        A.ReadFrom('[753.9427061066546]');
        Observer.Observe('array_getdecimal', Format(A.GetDecimal(0)));
        Clear(V);
        V.ReadFrom('753.9427061066546');
        Observer.Observe('value_readfrom', Format(V.AsDecimal()));
        Observer.Observe('value_astext', V.AsText());
        V.WriteTo(Json);
        Observer.Observe('value_writeto', Json);
        StreamOf('{"d":753.9427061066546}', InS);
        Clear(O);
        O.ReadFrom(InS);
        Observer.Observe('object_stream', Format(O.GetDecimal('d')));
        Clear(T);
        T.ReadFrom('753.9427061066546');
        Observer.Observe('token_readfrom', Format(T.AsValue().AsDecimal()));
        Clear(T);
        StreamOf('753.9427061066546', InS);
        T.ReadFrom(InS);
        Observer.Observe('token_stream', Format(T.AsValue().AsDecimal()));
        Clear(V);
        StreamOf('753.9427061066546', InS);
        V.ReadFrom(InS);
        Observer.Observe('value_stream', Format(V.AsDecimal()));
        Clear(A);
        StreamOf('[753.9427061066546]', InS);
        A.ReadFrom(InS);
        Observer.Observe('array_stream', Format(A.GetDecimal(0)));
        V.SetValue(753.9427061066546);
        Observer.Observe('setvalue', Format(V.AsDecimal()));
        Clear(O);
        O.Add('d', 753.9427061066546);
        Observer.Observe('added_decimal', Format(O.GetDecimal('d')));
        O.Replace('d', T);
        Observer.Observe('replaced_by_read', Format(O.GetDecimal('d')));
        Observer.Expect('object_getdecimal', '753.942706106654');
        Observer.Expect('selecttoken', '753.942706106654');
        Observer.Expect('value_variable', '753.942706106654');
        Observer.Expect('value_clone', '753.942706106654');
        Observer.Expect('added_value', '753.942706106654');
        Observer.Expect('array_getdecimal', '753.942706106654');
        Observer.Expect('value_readfrom', '753.942706106654');
        Observer.Expect('value_astext', '753.9427061066546');
        Observer.Expect('value_writeto', '753.9427061066546');
        Observer.Expect('object_stream', '753.942706106654');
        Observer.Expect('token_readfrom', '753.942706106654');
        Observer.Expect('token_stream', '753.942706106654');
        Observer.Expect('value_stream', '753.942706106654');
        Observer.Expect('array_stream', '753.942706106654');
        Observer.Expect('setvalue', '753.9427061066546');
        Observer.Expect('added_decimal', '753.9427061066546');
        Observer.Expect('replaced_by_read', '753.942706106654');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDecimal_BelowTheEighteenthDecimal_KeepsWhatFormatRounds()
    // Format shows 18 decimals; the Decimal itself holds the 15 digits.
    var
        D: Decimal;
    begin
        D := ValFrom('4e-19').AsDecimal();
        Observer.Observe('4e-19 is zero', Format(D = 0));
        Observer.Observe('4e-19 above zero', Format(D > 0));
        D := ValFrom('1.2345678901234567e-10').AsDecimal();
        Observer.Observe('e-10 times 1e10', Format(D * 10000000000.0));
        Observer.Observe('e-10 has 18 decimals', Format(D = 0.000000000123456789));
        Observer.Expect('4e-19 is zero', 'No');
        Observer.Expect('4e-19 above zero', 'Yes');
        Observer.Expect('e-10 times 1e10', '1.23456789012346');
        Observer.Expect('e-10 has 18 decimals', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure NavApp_GetResourceAsJson_GetDecimalOver15Digits_SameAsReadFrom()
    // The resource holds {"tie":753.9427061066546,"small":1.2345678901234567e-10,"over":1e29}.
    var
        O: JsonObject;
        T: JsonToken;
    begin
        O := NavApp.GetResourceAsJson('num/long-numbers.json');
        Observer.Observe('tie', Format(O.GetDecimal('tie')));
        Observer.Observe('small', Format(O.GetDecimal('small')));
        O.Get('over', T);
        Observer.Observe('over', Try(T.AsValue(), 'AsDecimal'));
        O.Get('tie', T);
        Observer.Observe('tie_text', T.AsValue().AsText());
        Observer.Expect('tie', '753.942706106654');
        Observer.Expect('small', '0.000000000123456789');
        Observer.Expect('over', 'error:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.Decimal18.|Conversion');
        Observer.Expect('tie_text', '753.9427061066546');
        Observer.Verify();
    end;

    local procedure StreamOf(Content: Text; var InS: InStream)
    var
        OutS: OutStream;
    begin
        Clear(Blob);
        Blob.CreateOutStream(OutS);
        OutS.WriteText(Content);
        Blob.CreateInStream(InS);
    end;
}
