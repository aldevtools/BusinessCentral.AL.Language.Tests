// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonobject/jsonobject-readfrom-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), Assert, Temp Blob (System Application); own codeunit 80504
// Probe: observe probe; every literal asserted below is what the corpus CI service tiers produced.
// Facts: JsonObject.ReadFrom(Text) / JsonArray.ReadFrom(Text) with a // line comment (before a value, after a value, at the end without a line break),
// an empty array element inside an object, Infinity / -Infinity / NaN as property values, and numbers with leading zeros and a fraction: the Boolean
// returned, the text written back and the JSON type of the value. JsonReadFrom.al pins /* */ comments, [1,,2], [Infinity] and [01].
// Second probe (al-runner issue 9817, PR 11811), the tests that call ReadAll: whether JsonObject, JsonToken, JsonArray and JsonValue read a text alike, from a Text
// and from an InStream of its UTF-8 bytes. Text and InStream agree in every cell. JsonToken and the typed read differ only where the root is of a kind the type cannot hold. Facts:
// - A repeated key keeps its first place and takes the last value: for any number and kind of members between, any place, any kind of value (an object is
//   replaced, not merged), several repeated keys, three times the same key, in the root object and one, two and five levels below it. Keys are compared by their text.
// - Every white space character (codes 9 to 13 and 32, U+0085, U+00A0, U+1680, U+2000 to U+200A, U+2028, U+2029, U+202F, U+205F, U+3000) is a blank before,
//   between and behind the tokens. U+200B, U+180E and the codes 27 and 31 are not.
// - A key without quotes holds letters and digits, `_` and `$`, also in the first place; outside ASCII measured with U+00E9, U+4E2D and the digits U+FF11 and U+0661.
// - A `//` comment reads after a brace, a member, a comma and a colon, also when a carriage return ends it, but not between a key and its colon.
// - A whole number with a leading zero is octal (010 is 8, 08 is not JSON), with a sign it is not (-010 is -10). 01.5 and 01e2 are not JSON, -01.5 is.
//   0x10 is 16, without a sign and up to 64 bits (0xFFFFFFFFFFFFFFFF is -1). .5, 5. and .5e1 read as decimals, 1e400 as the text Infinity, 1e-400 as 0.0.
// - The same numbers, `undefined`, Infinity and -Infinity read as a member value in the root object and one and five levels below it, as an element and as the whole text. An array may have empty elements (`undefined`).
// Measured with a standalone app on local BC 28.5 (Linux, W1, en-US session) on 2026-12-25; 27.5 and 29.0 by the CI of the pull request.
// BC versions: 27, 28, 29 (corpus CI)

codeunit 80504 "LT AY Json ReadFrom Tolerant"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Written: Text; // what the last successful read of ReadAll wrote back

    [TryFunction]
    local procedure TryObj(Src: Text; var O: JsonObject; var Ret: Boolean)
    begin
        Ret := O.ReadFrom(Src);
    end;

    [TryFunction]
    local procedure TryArr(Src: Text; var A: JsonArray; var Ret: Boolean)
    begin
        Ret := A.ReadFrom(Src);
    end;

    local procedure Kind(T: JsonToken): Text
    var
        V: JsonValue;
    begin
        if T.IsObject() then
            exit('object');
        if T.IsArray() then
            exit('array');
        V := T.AsValue();
        if V.IsNull() then
            exit('null');
        if V.IsUndefined() then
            exit('undefined');
        exit('value');
    end;

    local procedure Obj(var Observer: Codeunit "Probe Observer"; ObsKey: Text; Src: Text)
    var
        O: JsonObject;
        T: JsonToken;
        Ret: Boolean;
        Out: Text;
    begin
        ClearLastError();
        if TryObj(Src, O, Ret) then begin
            O.WriteTo(Out);
            if O.Get('a', T) then
                Out += ' a:' + Kind(T);
            Observer.Observe(ObsKey, Format(Ret) + ' ' + Out);
        end else
            Observer.ObserveError(ObsKey);
    end;

    local procedure Arr(var Observer: Codeunit "Probe Observer"; ObsKey: Text; Src: Text)
    var
        A: JsonArray;
        T: JsonToken;
        Ret: Boolean;
        Out: Text;
    begin
        ClearLastError();
        if TryArr(Src, A, Ret) then begin
            A.WriteTo(Out);
            if A.Get(0, T) then
                Out += ' 0:' + Kind(T) + '/' + Format(T);
            Observer.Observe(ObsKey, Format(Ret) + ' ' + Out);
        end else
            Observer.ObserveError(ObsKey);
    end;

    local procedure Lf(): Text
    var
        C: Char;
    begin
        C := 10;
        exit(Format(C));
    end;

    [Test]
    procedure ReadFrom_LineComments_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Obj(Observer, 'comment_after_value', '{"a":1 // c' + Lf() + '}');
        Obj(Observer, 'comment_before_key', '{// c' + Lf() + '"a":1}');
        Obj(Observer, 'comment_at_end_no_lf', '{"a":1} // c');
        Observer.Expect('comment_after_value', 'Yes {"a":1} a:value');
        Observer.Expect('comment_before_key', 'Yes {"a":1} a:value');
        Observer.Expect('comment_at_end_no_lf', 'Yes {"a":1} a:value');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_LineComments_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Obj(Observer, 'comment_unclosed_object', '{"a":1 // c }');
        Obj(Observer, 'comment_in_string', '{"a":"x // y"}');
        Arr(Observer, 'arr_comment', '[1, // c' + Lf() + '2]');
        Observer.Expect('comment_unclosed_object', 'No {}');
        Observer.Expect('comment_in_string', 'Yes {"a":"x // y"} a:value');
        Observer.Expect('arr_comment', 'Yes [1,2] 0:value/1');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_EmptyElementsAndSpecialNumbers_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Obj(Observer, 'obj_empty_elem', '{"a":[1,,2]}');
        Obj(Observer, 'obj_only_comma', '{"a":[,]}');
        Obj(Observer, 'obj_infinity', '{"a":Infinity}');
        Observer.Expect('obj_empty_elem', 'Yes {"a":[1,undefined,2]} a:array');
        Observer.Expect('obj_only_comma', 'Yes {"a":[undefined]} a:array');
        Observer.Expect('obj_infinity', 'Yes {"a":"Infinity"} a:value');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_EmptyElementsAndSpecialNumbers_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Obj(Observer, 'obj_neg_infinity', '{"a":-Infinity}');
        Obj(Observer, 'obj_nan', '{"a":NaN}');
        Arr(Observer, 'arr_neg_infinity', '[-Infinity]');
        Observer.Expect('obj_neg_infinity', 'Yes {"a":"-Infinity"} a:value');
        Observer.Expect('obj_nan', 'Yes {"a":"NaN"} a:value');
        Observer.Expect('arr_neg_infinity', 'Yes ["-Infinity"] 0:value/"-Infinity"');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_LeadingZerosWithFraction_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Arr(Observer, 'zero_one_point_five', '[01.5]');
        Arr(Observer, 'zero_zero_point_five', '[00.5]');
        Arr(Observer, 'zero_zero_seven', '[007]');
        Observer.Expect('zero_one_point_five', 'No []');
        Observer.Expect('zero_zero_point_five', 'No []');
        Observer.Expect('zero_zero_seven', 'Yes [7] 0:value/7');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_LeadingZerosWithFraction_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Arr(Observer, 'neg_zero_one_point_five', '[-01.5]');
        Arr(Observer, 'zero_one_e2', '[01e2]');
        Obj(Observer, 'obj_zero_one_point_five', '{"a":01.50}');
        Observer.Expect('neg_zero_one_point_five', 'Yes [-1.5] 0:value/-1.5');
        Observer.Expect('zero_one_e2', 'No []');
        Observer.Expect('obj_zero_one_point_five', 'No {}');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_RepeatedKey_MembersBetween()
    // CLAIM: a repeated key keeps its first place and takes the last value, whatever stands between: 2 and 10 members, a text, an object, an array, or true, null and a decimal.
    begin
        Assert.AreEqual('ok {"a":4,"b":2,"c":3}', ReadAll('object', '{"a":1,"b":2,"c":3,"a":4}'), 'r-2-between');
        Assert.AreEqual('ok {"a":11,"b":1,"c":2,"d":3,"e":4,"f":5,"g":6,"h":7,"i":8,"j":9,"k":10}', ReadAll('object', '{"a":0,"b":1,"c":2,"d":3,"e":4,"f":5,"g":6,"h":7,"i":8,"j":9,"k":10,"a":11}'), 'r-10-between');
        Assert.AreEqual('ok {"a":3,"b":"x"}', ReadAll('object', '{"a":1,"b":"x","a":3}'), 'r-text-between');
        Assert.AreEqual('ok {"a":3,"b":{"d":1}}', ReadAll('object', '{"a":1,"b":{"d":1},"a":3}'), 'r-object-between');
        Assert.AreEqual('ok {"a":3,"b":[1,2]}', ReadAll('object', '{"a":1,"b":[1,2],"a":3}'), 'r-array-between');
        Assert.AreEqual('ok {"a":3,"b":true,"c":null,"d":1.5}', ReadAll('object', '{"a":1,"b":true,"c":null,"d":1.5,"a":3}'), 'r-mixed-between');
    end;

    [Test]
    procedure ReadFrom_RepeatedKey_Position()
    // CLAIM: the same when the repeated key is a middle or the last-but-one member, next to its first place, or followed by members.
    begin
        Assert.AreEqual('ok {"x":0,"a":3,"b":2,"y":4}', ReadAll('object', '{"x":0,"a":1,"b":2,"a":3,"y":4}'), 'r-middle');
        Assert.AreEqual('ok {"x":0,"a":3,"b":2}', ReadAll('object', '{"x":0,"a":1,"b":2,"a":3}'), 'r-last-but-one');
        Assert.AreEqual('ok {"x":0,"a":2}', ReadAll('object', '{"x":0,"a":1,"a":2}'), 'r-adjacent-second');
        Assert.AreEqual('ok {"a":2,"b":3}', ReadAll('object', '{"a":1,"a":2,"b":3}'), 'r-adjacent-then-more');
        Assert.AreEqual('ok {"a":3,"b":2,"c":4}', ReadAll('object', '{"a":1,"b":2,"a":3,"c":4}'), 'r-then-more');
        Assert.AreEqual('ok {"a":3,"b":2}', ReadAll('object', '{"a":1,"b":2,"a":3,}'), 'r-trailing-comma');
    end;

    [Test]
    procedure ReadFrom_RepeatedKey_ValuesOfOneKind()
    // CLAIM: the same for every kind of value; an object or array is replaced, not merged.
    begin
        Assert.AreEqual('ok {"a":2.25,"b":2}', ReadAll('object', '{"a":1.5,"b":2,"a":2.25}'), 'r-decimal');
        Assert.AreEqual('ok {"a":"y","b":2}', ReadAll('object', '{"a":"x","b":2,"a":"y"}'), 'r-text');
        Assert.AreEqual('ok {"a":false,"b":2}', ReadAll('object', '{"a":true,"b":2,"a":false}'), 'r-boolean');
        Assert.AreEqual('ok {"a":null,"b":2}', ReadAll('object', '{"a":null,"b":2,"a":null}'), 'r-null');
        Assert.AreEqual('ok {"a":{"y":2},"b":2}', ReadAll('object', '{"a":{"x":1,"z":3},"b":2,"a":{"y":2}}'), 'r-object');
        Assert.AreEqual('ok {"a":[3],"b":2}', ReadAll('object', '{"a":[1,2],"b":2,"a":[3]}'), 'r-array');
        Assert.AreEqual('ok {"a":{"y":2}}', ReadAll('object', '{"a":{"x":1},"a":{"y":2}}'), 'r-object-adjacent');
        Assert.AreEqual('ok {"a":[3]}', ReadAll('object', '{"a":[1,2],"a":[3]}'), 'r-array-adjacent');
    end;

    [Test]
    procedure ReadFrom_RepeatedKey_ChangeOfKind()
    // CLAIM: the same when the later value is of another kind.
    begin
        Assert.AreEqual('ok {"a":"x","b":2}', ReadAll('object', '{"a":1,"b":2,"a":"x"}'), 'r-number-text');
        Assert.AreEqual('ok {"a":1.5,"b":2}', ReadAll('object', '{"a":"x","b":2,"a":1.5}'), 'r-text-decimal');
        Assert.AreEqual('ok {"a":{"x":1},"b":2}', ReadAll('object', '{"a":1,"b":2,"a":{"x":1}}'), 'r-number-object');
        Assert.AreEqual('ok {"a":1,"b":2}', ReadAll('object', '{"a":{"x":1},"b":2,"a":1}'), 'r-object-number');
        Assert.AreEqual('ok {"a":null,"b":2}', ReadAll('object', '{"a":[1],"b":2,"a":null}'), 'r-array-null');
        Assert.AreEqual('ok {"a":[1],"b":2}', ReadAll('object', '{"a":null,"b":2,"a":[1]}'), 'r-null-array');
        Assert.AreEqual('ok {"a":[1],"b":2}', ReadAll('object', '{"a":{"x":1},"b":2,"a":[1]}'), 'r-object-array');
        Assert.AreEqual('ok {"a":0,"b":2}', ReadAll('object', '{"a":true,"b":2,"a":0}'), 'r-boolean-number');
    end;

    [Test]
    procedure ReadFrom_RepeatedKey_TwoKeys()
    // CLAIM: the same for two different repeated keys, one after the other, nested and crossed.
    begin
        Assert.AreEqual('ok {"a":2,"b":4}', ReadAll('object', '{"a":1,"a":2,"b":3,"b":4}'), 'r-two-in-turn');
        Assert.AreEqual('ok {"a":3,"b":4}', ReadAll('object', '{"a":1,"b":2,"a":3,"b":4}'), 'r-two-crossed');
        Assert.AreEqual('ok {"a":4,"b":3}', ReadAll('object', '{"a":1,"b":2,"b":3,"a":4}'), 'r-two-nested');
        Assert.AreEqual('ok {"a":4,"b":3,"c":5}', ReadAll('object', '{"a":1,"b":2,"c":5,"b":3,"a":4}'), 'r-two-apart');
    end;

    [Test]
    procedure ReadFrom_RepeatedKey_ThreeTimes()
    // CLAIM: the same for a key that stands three times, with members between or next to each other.
    begin
        Assert.AreEqual('ok {"a":5,"b":2,"c":4}', ReadAll('object', '{"a":1,"b":2,"a":3,"c":4,"a":5}'), 'r-three-apart');
        Assert.AreEqual('ok {"a":3}', ReadAll('object', '{"a":1,"a":2,"a":3}'), 'r-three-adjacent');
        Assert.AreEqual('ok {"a":4,"b":3}', ReadAll('object', '{"a":1,"a":2,"b":3,"a":4}'), 'r-three-adjacent-first');
        Assert.AreEqual('ok {"a":4,"b":2}', ReadAll('object', '{"a":1,"b":2,"a":3,"a":4}'), 'r-three-adjacent-last');
    end;

    [Test]
    procedure ReadFrom_RepeatedKey_NestedObject()
    // CLAIM: the same in an object below the root, as a member, in an array, two levels down, and in both the root and the nested object.
    begin
        Assert.AreEqual('ok {"n":{"a":3,"b":2}}', ReadAll('object', '{"n":{"a":1,"b":2,"a":3}}'), 'r-nested');
        Assert.AreEqual('ok {"n":{"a":2}}', ReadAll('object', '{"n":{"a":1,"a":2}}'), 'r-nested-adjacent');
        Assert.AreEqual('ok {"n":{"x":0,"a":[1],"b":"t","y":4}}', ReadAll('object', '{"n":{"x":0,"a":1,"b":"t","a":[1],"y":4}}'), 'r-nested-middle');
        Assert.AreEqual('ok {"n":{"a":5,"b":4}}', ReadAll('object', '{"n":{"a":1,"b":2,"a":3,"b":4,"a":5}}'), 'r-nested-two-three');
        Assert.AreEqual('ok {"n":[{"a":3,"b":2}]}', ReadAll('object', '{"n":[{"a":1,"b":2,"a":3}]}'), 'r-nested-in-array');
        Assert.AreEqual('ok {"m":{"n":{"a":3,"b":2}}}', ReadAll('object', '{"m":{"n":{"a":1,"b":2,"a":3}}}'), 'r-nested-deeper');
        Assert.AreEqual('ok {"a":{"b":[{"c":{"d":{"k":3,"l":2}}}]}}', ReadAll('object', '{"a":{"b":[{"c":{"d":{"k":1,"l":2,"k":3}}}]}}'), 'r-nested-five-levels');
        Assert.AreEqual('ok {"a":{"b":3,"a":2},"b":2}', ReadAll('object', '{"a":{"a":1,"b":2,"a":3},"b":2,"a":{"b":1,"a":2,"b":3}}'), 'r-nested-and-root');
    end;

    [Test]
    procedure ReadFrom_RepeatedKey_KeyWritten()
    // CLAIM: whether two keys are the same is decided by the text of the key: quotes, no quotes and an escape do not matter, the case does.
    begin
        Assert.AreEqual('ok {"a":1,"b":2,"A":3}', ReadAll('object', '{"a":1,"b":2,"A":3}'), 'r-case');
        Assert.AreEqual('ok {"a":3,"b":2}', ReadAll('object', '{"a":1,"b":2,''a'':3}'), 'r-single-quoted');
        Assert.AreEqual('ok {"a":3,"b":2}', ReadAll('object', '{"a":1,"b":2,a:3}'), 'r-unquoted');
        Assert.AreEqual('ok {"a":3,"b":2}', ReadAll('object', '{"a":1,"b":2,"\u0061":3}'), 'r-escaped');
        Assert.AreEqual('ok {"":3,"b":2}', ReadAll('object', '{"":1,"b":2,"":3}'), 'r-empty-key');
        Assert.AreEqual('ok {"a":1,"b":2,"a ":3}', ReadAll('object', '{"a":1,"b":2,"a ":3}'), 'r-blank-in-key');
        Assert.AreEqual('ok {"é":3,"b":2}', ReadAll('object', '{"é":1,"b":2,"é":3}'), 'r-non-ascii-key');
    end;

    [Test]
    procedure ReadFrom_RepeatedKey_Broken()
    // CLAIM: a text that breaks at or after the repeated key is not JSON.
    begin
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":1,"b":2,"a":}'), 'r-no-value');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":1,"b":2,"a"}'), 'r-no-colon');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":1,"b":2,"a":3'), 'r-not-closed');
    end;

    [Test]
    procedure ReadFrom_RepeatedKey_InArray()
    // CLAIM: the same for an object that is an element of the root array.
    begin
        Assert.AreEqual('ok [{"a":3,"b":2}]', ReadAll('array', '[{"a":1,"b":2,"a":3}]'), 'r-array-root');
        Assert.AreEqual('ok [{"a":2}]', ReadAll('array', '[{"a":1,"a":2}]'), 'r-array-root-adjacent');
        Assert.AreEqual('ok [{"x":0,"a":null,"b":"t","c":2}]', ReadAll('array', '[{"x":0,"a":1,"b":"t","a":{"y":1},"c":2,"a":null}]'), 'r-array-root-three');
        Assert.AreEqual('ok [[{"a":3,"b":2}],{"n":{"a":3,"b":2}}]', ReadAll('array', '[[{"a":1,"b":2,"a":3}],{"n":{"a":1,"b":2,"a":3}}]'), 'r-array-root-deeper');
    end;

    [Test]
    procedure ReadFrom_RepeatedKey_ObjectIntoArray()
    // CLAIM: the same: an object for a JsonArray.
    begin
        Assert.AreEqual('E InvalidJsonType JSON tokens of type ''Object'' are not supported by this implementation. token: ok {"a":4,"b":2,"c":3} token stream: ok {"a":4,"b":2,"c":3}', ReadAll('array', '{"a":1,"b":2,"c":3,"a":4}'), 'r-2-between');
    end;

    [Test]
    procedure ReadFrom_RepeatedKey_IntoValue()
    // CLAIM: the same: an object and an array for a JsonValue.
    begin
        Assert.AreEqual('E InvalidJsonType JSON tokens of type ''Object'' are not supported by this implementation.', ReadAll('value', '{"a":1,"b":2,"c":3,"a":4}'), 'r-2-between');
        Assert.AreEqual('E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation.', ReadAll('value', '[{"a":1,"b":2,"a":3}]'), 'r-array-root');
    end;

    [Test]
    procedure ReadFrom_WhiteSpace_BeforeObject()
    // CLAIM: every white space character before the object is a blank; a zero-width space and an escape character are not.
    begin
        Assert.AreEqual('ok {"x":1}', ReadAll('object', C(11) + '{"x":1}'), 'w-vertical-tab');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', C(12) + '{"x":1}'), 'w-form-feed');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', ' ' + C(11) + C(10) + C(12) + C(9) + '{"x":1}'), 'w-mixed');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', C(133) + '{"x":1}'), 'w-next-line');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', C(160) + '{"x":1}'), 'w-no-break-space');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', C(5760) + '{"x":1}'), 'w-ogham-space');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', C(8195) + '{"x":1}'), 'w-em-space');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', C(8232) + '{"x":1}'), 'w-line-separator');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', C(8233) + '{"x":1}'), 'w-paragraph-separator');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', C(8239) + '{"x":1}'), 'w-narrow-space');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', C(8287) + '{"x":1}'), 'w-math-space');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', C(12288) + '{"x":1}'), 'w-ideographic-space');
        Assert.AreEqual('ok {"x":1,"y":[2,"z"]}', ReadAll('object', EveryWhiteSpace()), 'w-every-one');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', C(8203) + '{"x":1}'), 'w-zero-width-space');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', C(6158) + '{"x":1}'), 'w-mongolian-separator');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', C(27) + '{"x":1}'), 'w-escape-character');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', C(31) + '{"x":1}'), 'w-unit-separator');
    end;

    [Test]
    procedure ReadFrom_WhiteSpace_NoObjectBehind()
    // CLAIM: white space before an array, before text that is no JSON, and alone.
    begin
        Assert.AreEqual('E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. token: ok [1] token stream: ok [1]', ReadAll('object', C(11) + '[1]'), 'w-vertical-tab-array');
        Assert.AreEqual('E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. token: ok [1] token stream: ok [1]', ReadAll('object', C(12) + '[1]'), 'w-form-feed-array');
        Assert.AreEqual('E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. token: ok [1] token stream: ok [1]', ReadAll('object', C(160) + '[1]'), 'w-no-break-space-array');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', C(11) + 'abc'), 'w-vertical-tab-text');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', C(12) + 'abc'), 'w-form-feed-text');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', C(11)), 'w-vertical-tab-only');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', C(12)), 'w-form-feed-only');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', C(160)), 'w-no-break-space-only');
    end;

    [Test]
    procedure ReadFrom_WhiteSpace_InsideObject()
    // CLAIM: the same characters between the tokens of an object.
    begin
        Assert.AreEqual('ok {"x":1}', ReadAll('object', '{' + C(12) + '"x":1}'), 'w-in-open-form-feed');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', '{' + C(11) + '"x":1}'), 'w-in-open-vertical-tab');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', '{' + C(160) + '"x":1}'), 'w-in-open-no-break-space');
        Assert.AreEqual('ok {}', ReadAll('object', '{' + C(11) + C(12) + C(160) + '}'), 'w-in-empty');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', '{"x"' + C(12) + ':1}'), 'w-in-key-form-feed');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', '{"x"' + C(160) + ':1}'), 'w-in-key-no-break-space');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', '{"x":' + C(12) + '1}'), 'w-in-colon-form-feed');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', '{"x":' + C(11) + '1}'), 'w-in-colon-vertical-tab');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', '{"x":' + C(160) + '1}'), 'w-in-colon-no-break-space');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', '{"x":1' + C(12) + '}'), 'w-in-number-form-feed');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', '{"x":1' + C(11) + '}'), 'w-in-number-vertical-tab');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', '{"x":1' + C(160) + '}'), 'w-in-number-no-break-space');
        Assert.AreEqual('ok {"x":"a"}', ReadAll('object', '{"x":"a"' + C(160) + '}'), 'w-in-string-no-break-space');
        Assert.AreEqual('ok {"x":true}', ReadAll('object', '{"x":true' + C(11) + '}'), 'w-in-word-vertical-tab');
        Assert.AreEqual('ok {"x":null}', ReadAll('object', '{"x":null' + C(160) + '}'), 'w-in-word-no-break-space');
        Assert.AreEqual('ok {"x":1,"y":2}', ReadAll('object', '{"x":1,' + C(12) + '"y":2}'), 'w-in-comma-form-feed');
        Assert.AreEqual('ok {"x":1,"y":2}', ReadAll('object', '{"x":1,' + C(160) + '"y":2}'), 'w-in-comma-no-break-space');
    end;

    [Test]
    procedure ReadFrom_WhiteSpace_InsideArray()
    // CLAIM: the same characters between the elements of an array, and behind the text.
    begin
        Assert.AreEqual('ok {"x":[1]}', ReadAll('object', '{"x":[' + C(12) + '1]}'), 'w-in-array-open');
        Assert.AreEqual('ok {"x":[]}', ReadAll('object', '{"x":[' + C(11) + ']}'), 'w-in-array-empty');
        Assert.AreEqual('ok {"x":[1,2]}', ReadAll('object', '{"x":[1,' + C(11) + '2]}'), 'w-in-array-comma');
        Assert.AreEqual('ok {"x":[1,2]}', ReadAll('object', '{"x":[1' + C(12) + ',2' + C(11) + ']}'), 'w-in-array-end');
        Assert.AreEqual('ok {"x":[1,2]}', ReadAll('object', '{"x":[' + C(160) + '1' + C(160) + ',' + C(160) + '2' + C(160) + ']}'), 'w-in-array-no-break-space');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', '{' + C(11) + '/* c */' + C(12) + '"x":1}'), 'w-in-comment');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', '{"x":1}' + C(12)), 'w-behind-form-feed');
        Assert.AreEqual('ok {"x":1}', ReadAll('object', '{"x":1}' + C(160)), 'w-behind-no-break-space');
    end;

    [Test]
    procedure ReadFrom_WhiteSpace_RootArray()
    // CLAIM: the same characters for a text that is an array.
    begin
        Assert.AreEqual('ok [1,2]', ReadAll('array', C(11) + '[' + C(11) + '1' + C(11) + ',' + C(11) + '2' + C(11) + ']' + C(11)), 'w-root-array-vertical-tab');
        Assert.AreEqual('ok ["a",true]', ReadAll('array', C(12) + '[' + C(12) + '"a"' + C(12) + ',' + C(12) + 'true' + C(12) + ']' + C(12)), 'w-root-array-form-feed');
    end;

    [Test]
    procedure ReadFrom_WhiteSpace_RootValue()
    // CLAIM: white space around a text that is one value.
    begin
        Assert.AreEqual('ok "a"', ReadAll('scalar', C(11) + '"a"' + C(11)), 's-text-vertical-tab');
        Assert.AreEqual('ok 1', ReadAll('scalar', C(12) + '1' + C(12)), 's-number-form-feed');
        Assert.AreEqual('ok true', ReadAll('scalar', C(160) + 'true' + C(160)), 's-boolean-no-break-space');
        Assert.AreEqual('ok null', ReadAll('scalar', C(11) + 'null' + C(11)), 's-null-vertical-tab');
    end;

    [Test]
    procedure ReadFrom_Object_ArrayElements()
    // CLAIM: empty elements of an array in the object.
    begin
        Assert.AreEqual('ok {"a":[undefined,1]}', ReadAll('object', '{"a":[,1]}'), 'o-leading-comma');
        Assert.AreEqual('ok {"a":[1,undefined,2]}', ReadAll('object', '{"a":[1,,2]}'), 'o-double-comma');
        Assert.AreEqual('ok {"a":[undefined]}', ReadAll('object', '{"a":[,]}'), 'o-comma-only');
        Assert.AreEqual('ok {"a":[1]}', ReadAll('object', '{"a":[1,]}'), 'o-trailing-comma');
    end;

    [Test]
    procedure ReadFrom_Object_Numbers()
    // CLAIM: numbers and words outside strict JSON as member values.
    begin
        Assert.AreEqual('ok {"a":"Infinity"}', ReadAll('object', '{"a":Infinity}'), 'o-infinity');
        Assert.AreEqual('ok {"a":"-Infinity"}', ReadAll('object', '{"a":-Infinity}'), 'o-minus-infinity');
        Assert.AreEqual('ok {"a":"NaN"}', ReadAll('object', '{"a":NaN}'), 'o-nan');
        Assert.AreEqual('ok {"a":1}', ReadAll('object', '{"a":01}'), 'o-leading-zero');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":01.5}'), 'o-leading-zero-fraction');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":01e2}'), 'o-leading-zero-exponent');
        Assert.AreEqual('ok {"a":-1.5}', ReadAll('object', '{"a":-01.5}'), 'o-minus-leading-zero-fraction');
        Assert.AreEqual('ok {"a":0.5}', ReadAll('object', '{"a":.5}'), 'o-leading-point');
        Assert.AreEqual('ok {"a":5.0}', ReadAll('object', '{"a":5.}'), 'o-trailing-point');
        Assert.AreEqual('ok {"a":16}', ReadAll('object', '{"a":0x10}'), 'o-hexadecimal');
        Assert.AreEqual('ok {"a":"Infinity"}', ReadAll('object', '{"a":1e400}'), 'o-beyond-double');
        Assert.AreEqual('ok {"a":undefined}', ReadAll('object', '{"a":undefined}'), 'o-undefined');
    end;

    [Test]
    procedure ReadFrom_Object_NumbersWithPointOrExponent()
    // CLAIM: a number that starts or ends with its decimal point, with a sign or an exponent.
    begin
        Assert.AreEqual('ok {"a":-0.5}', ReadAll('object', '{"a":-.5}'), 'o-minus-leading-point');
        Assert.AreEqual('ok {"a":-5.0}', ReadAll('object', '{"a":-5.}'), 'o-minus-trailing-point');
        Assert.AreEqual('ok {"a":5.0}', ReadAll('object', '{"a":.5e1}'), 'o-leading-point-exponent');
        Assert.AreEqual('ok {"a":50.0}', ReadAll('object', '{"a":5.e1}'), 'o-trailing-point-exponent');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":.}'), 'o-point-only');
        Assert.AreEqual('ok {"a":0.0}', ReadAll('object', '{"a":0.}'), 'o-zero-point');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":01.}'), 'o-leading-zero-trailing-point');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":1e}'), 'o-exponent-empty');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":+1}'), 'o-plus');
        Assert.AreEqual('ok {"a":"-Infinity"}', ReadAll('object', '{"a":-1e400}'), 'o-minus-beyond-double');
        Assert.AreEqual('ok {"a":0.0}', ReadAll('object', '{"a":1e-400}'), 'o-below-double');
    end;

    [Test]
    procedure ReadFrom_Object_NumbersWithLeadingZero()
    // CLAIM: a whole number with leading zeros, also with digits that no octal number has, with a sign and an exponent.
    begin
        Assert.AreEqual('ok {"a":8}', ReadAll('object', '{"a":010}'), 'o-zero-ten');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":08}'), 'o-zero-eight');
        Assert.AreEqual('ok {"a":0}', ReadAll('object', '{"a":00}'), 'o-zero-zero');
        Assert.AreEqual('ok {"a":-10}', ReadAll('object', '{"a":-010}'), 'o-minus-zero-ten');
        Assert.AreEqual('ok {"a":-100.0}', ReadAll('object', '{"a":-01e2}'), 'o-minus-zero-exponent');
        Assert.AreEqual('ok {"a":-15.0}', ReadAll('object', '{"a":-01.5e1}'), 'o-minus-zero-fraction-exponent');
    end;

    [Test]
    procedure ReadFrom_Object_NumbersHexadecimal()
    // CLAIM: a hexadecimal number: capital letters, a sign, no digits, other letters, and more than a BigInteger holds.
    begin
        Assert.AreEqual('ok {"a":255}', ReadAll('object', '{"a":0XfF}'), 'o-hex-capital');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":-0x10}'), 'o-hex-minus');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":0x}'), 'o-hex-empty');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":0x1g}'), 'o-hex-other-letter');
        Assert.AreEqual('ok {"a":9223372036854775807}', ReadAll('object', '{"a":0x7FFFFFFFFFFFFFFF}'), 'o-hex-largest');
        Assert.AreEqual('ok {"a":-1}', ReadAll('object', '{"a":0xFFFFFFFFFFFFFFFF}'), 'o-hex-all-bits');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":0x10000000000000000}'), 'o-hex-beyond');
    end;

    [Test]
    procedure ReadFrom_Object_Words()
    // CLAIM: words that go on, or are not written in full.
    begin
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":truex}'), 'o-word-true-more');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":undefinedx}'), 'o-word-undefined-more');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":Infinityx}'), 'o-word-infinity-more');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":-NaN}'), 'o-word-minus-nan');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":undef}'), 'o-word-cut');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":True}'), 'o-word-capital');
    end;

    [Test]
    procedure ReadFrom_Object_NumbersDeeper()
    // CLAIM: the same numbers and words in a nested object and in an array in it.
    begin
        Assert.AreEqual('ok {"o":{"a":0.5,"b":5.0,"c":16,"d":-1.5,"e":"Infinity","f":undefined,"g":"Infinity","h":"-Infinity"}}', ReadAll('object', '{"o":{"a":.5,"b":5.,"c":0x10,"d":-01.5,"e":1e400,"f":undefined,"g":Infinity,"h":-Infinity}}'), 'o-deeper-members');
        Assert.AreEqual('ok {"o":{"a":[0.5,5.0,16,-1.5,"Infinity",undefined,"Infinity","-Infinity"]}}', ReadAll('object', '{"o":{"a":[.5,5.,0x10,-01.5,1e400,undefined,Infinity,-Infinity]}}'), 'o-deeper-elements');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"o":{"a":01.5}}'), 'o-deeper-leading-zero-fraction');
        Assert.AreEqual('ok {"o":{"a":[undefined,1]}}', ReadAll('object', '{"o":{"a":[,1]}}'), 'o-deeper-empty-element');
        Assert.AreEqual('ok {"a":{"b":[{"c":{"d":{"e":0.5,"f":5.0,"g":16,"h":-1.5,"i":"Infinity","j":undefined,"k":"Infinity","l":"-Infinity","m":8,"n":[undefined,1]}}}]}}', ReadAll('object', '{"a":{"b":[{"c":{"d":{"e":.5,"f":5.,"g":0x10,"h":-01.5,"i":1e400,"j":undefined,"k":Infinity,"l":-Infinity,"m":010,"n":[,1]}}}]}}'), 'o-five-levels');
    end;

    [Test]
    procedure ReadFrom_RootArray_NumbersAndWords()
    // CLAIM: the same numbers, words and empty elements as elements of the root array.
    begin
        Assert.AreEqual('ok [0.5,5.0,-0.5,16,-1.5,"Infinity","-Infinity",8,-10,0]', ReadAll('array', '[.5,5.,-.5,0x10,-01.5,1e400,-1e400,010,-010,00]'), 'a-numbers');
        Assert.AreEqual('ok [undefined,"Infinity","-Infinity","NaN"]', ReadAll('array', '[undefined,Infinity,-Infinity,NaN]'), 'a-words');
        Assert.AreEqual('ok [undefined,1,undefined,2,undefined]', ReadAll('array', '[,1,,2,,]'), 'a-empty-elements');
        Assert.AreEqual('ok [[undefined,0.5],[8,{"a":[undefined]}]]', ReadAll('array', '[[,.5],[010,{"a":[,]}]]'), 'a-nested');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('array', '[08]'), 'a-zero-eight');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('array', '[01.5]'), 'a-leading-zero-fraction');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('array', '[01e2]'), 'a-leading-zero-exponent');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('array', '[-0x10]'), 'a-hex-minus');
    end;

    [Test]
    procedure ReadFrom_RootValue_NumbersAndWords()
    // CLAIM: the same numbers and words as the whole text.
    begin
        Assert.AreEqual('ok 0.5', ReadAll('scalar', '.5'), 's-leading-point');
        Assert.AreEqual('ok 5.0', ReadAll('scalar', '5.'), 's-trailing-point');
        Assert.AreEqual('ok 16', ReadAll('scalar', '0x10'), 's-hexadecimal');
        Assert.AreEqual('ok -1.5', ReadAll('scalar', '-01.5'), 's-minus-leading-zero-fraction');
        Assert.AreEqual('ok "Infinity"', ReadAll('scalar', '1e400'), 's-beyond-double');
        Assert.AreEqual('ok "-Infinity"', ReadAll('scalar', '-1e400'), 's-minus-beyond-double');
        Assert.AreEqual('ok 8', ReadAll('scalar', '010'), 's-zero-ten');
        Assert.AreEqual('ok -10', ReadAll('scalar', '-010'), 's-minus-zero-ten');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('scalar', '08'), 's-zero-eight');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('scalar', '01.5'), 's-leading-zero-fraction');
        Assert.AreEqual('ok undefined', ReadAll('scalar', 'undefined'), 's-undefined');
        Assert.AreEqual('ok "Infinity"', ReadAll('scalar', 'Infinity'), 's-infinity');
        Assert.AreEqual('ok "-Infinity"', ReadAll('scalar', '-Infinity'), 's-minus-infinity');
        Assert.AreEqual('ok "NaN"', ReadAll('scalar', 'NaN'), 's-nan');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('scalar', 'undefinedx'), 's-word-more');
    end;

    [Test]
    procedure ReadFrom_Object_ControlCharactersInText()
    // CLAIM: raw control characters in a text, a key and a single-quoted text of the object.
    begin
        Assert.AreEqual('ok {"a":"x\ty"}', ReadAll('object', '{"a":"x' + C(9) + 'y"}'), 'o-raw-tab');
        Assert.AreEqual('ok {"a":"x\ny"}', ReadAll('object', '{"a":"x' + C(10) + 'y"}'), 'o-raw-line-feed');
        Assert.AreEqual('ok {"a":"x\ry"}', ReadAll('object', '{"a":"x' + C(13) + 'y"}'), 'o-raw-return');
        Assert.AreEqual('ok {"a":"x\u0001y"}', ReadAll('object', '{"a":"x' + C(1) + 'y"}'), 'o-raw-1');
        Assert.AreEqual('ok {"a":"x\u000by"}', ReadAll('object', '{"a":"x' + C(11) + 'y"}'), 'o-raw-11');
        Assert.AreEqual('ok {"a":"x\u001fy"}', ReadAll('object', '{"a":"x' + C(31) + 'y"}'), 'o-raw-31');
        Assert.AreEqual('ok {"a\tb":1}', ReadAll('object', '{"a' + C(9) + 'b":1}'), 'o-raw-tab-key');
        Assert.AreEqual('ok {"a\u000bb":1}', ReadAll('object', '{"a' + C(11) + 'b":1}'), 'o-raw-11-key');
        Assert.AreEqual('ok {"a":"x\ty"}', ReadAll('object', '{''a'':''x' + C(9) + 'y''}'), 'o-raw-tab-single');
        Assert.AreEqual('ok {"a":{"b":["x\ty"]}}', ReadAll('object', '{"a":{"b":["x' + C(9) + 'y"]}}'), 'o-raw-tab-nested');
    end;

    [Test]
    procedure ReadFrom_Object_Comments()
    // CLAIM: a line comment in the object: after the brace, a member, a comma and a colon, and one that a carriage return ends.
    begin
        Assert.AreEqual('ok {"a":1}', ReadAll('object', '{// c' + C(10) + '"a":1}'), 'o-comment-open');
        Assert.AreEqual('ok {"a":1}', ReadAll('object', '{"a":1 // c' + C(10) + '}'), 'o-comment-member');
        Assert.AreEqual('ok {"a":1,"b":2}', ReadAll('object', '{"a":1,// c' + C(10) + '"b":2}'), 'o-comment-comma');
        Assert.AreEqual('ok {"a":1}', ReadAll('object', '{"a":// c' + C(10) + '1}'), 'o-comment-colon');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a"// c' + C(10) + ':1}'), 'o-comment-key');
        Assert.AreEqual('ok {"a":1}', ReadAll('object', '{// c' + C(13) + '"a":1}'), 'o-comment-return');
        Assert.AreEqual('ok {"a":1}', ReadAll('object', '{"a":1 // c' + C(13) + '}'), 'o-comment-member-return');
        Assert.AreEqual('ok {"a":1,"b":2}', ReadAll('object', '{"a":1,// c' + C(13) + '"b":2}'), 'o-comment-comma-return');
        Assert.AreEqual('ok {"a":1}', ReadAll('object', '{"a":// c' + C(13) + '1}'), 'o-comment-colon-return');
        Assert.AreEqual('ok {"a":1}', ReadAll('object', '{// c' + C(10) + '// d' + C(10) + '"a":1}'), 'o-comment-two');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":1 // c }'), 'o-comment-open-end');
        Assert.AreEqual('ok {"a":[1,2]}', ReadAll('object', '{"a":[1,// c' + C(10) + '2]}'), 'o-comment-in-array');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"a":1 /* c }'), 'o-comment-block-not-closed');
    end;

    [Test]
    procedure ReadFrom_UnquotedKey()
    // CLAIM: which characters a key without quotes may hold.
    begin
        Assert.AreEqual('ok {"1a":1}', ReadAll('object', '{1a:1}'), 'q-digit-first');
        Assert.AreEqual('ok {"12":1}', ReadAll('object', '{12:1}'), 'q-digits');
        Assert.AreEqual('ok {"$a$":1}', ReadAll('object', '{$a$:1}'), 'q-dollar');
        Assert.AreEqual('ok {"_a1":1}', ReadAll('object', '{_a1:1}'), 'q-underscore-digit');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{a-b:1}'), 'q-minus');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{a.b:1}'), 'q-dot');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{a b:1}'), 'q-blank');
        Assert.AreEqual('ok {"a":1}', ReadAll('object', '{a :1}'), 'q-blank-behind');
        Assert.AreEqual('ok {"é":1}', ReadAll('object', '{é:1}'), 'q-letter');
        Assert.AreEqual('ok {"aé":1}', ReadAll('object', '{aé:1}'), 'q-letter-later');
        Assert.AreEqual('ok {"中":1}', ReadAll('object', '{' + C(20013) + ':1}'), 'q-han');
        Assert.AreEqual('ok {"a１":1}', ReadAll('object', '{a' + C(65297) + ':1}'), 'q-other-digit');
        Assert.AreEqual('ok {"１":1}', ReadAll('object', '{' + C(65297) + ':1}'), 'q-other-digit-first');
        Assert.AreEqual('ok {"١a":1}', ReadAll('object', '{' + C(1633) + 'a:1}'), 'q-arabic-digit-first');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{a' + C(178) + ':1}'), 'q-superscript');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{ae' + C(769) + ':1}'), 'q-combining');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{' + C(8220) + 'x' + C(8221) + ':1}'), 'q-smart-quotes');
    end;

    [Test]
    procedure ReadFrom_NoObject_OtherTexts()
    // CLAIM: a decimal, an empty array, an empty object and texts with characters outside ASCII.
    begin
        Assert.AreEqual('E InvalidJsonType JSON tokens of type ''Float'' are not supported by this implementation. token: ok 1.5 token stream: ok 1.5', ReadAll('object', '1.5'), 'n-decimal');
        Assert.AreEqual('E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. token: ok [] token stream: ok []', ReadAll('object', '[]'), 'n-empty-array');
        Assert.AreEqual('ok {}', ReadAll('object', '{}'), 'n-empty-object');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', 'é'), 'n-non-ascii-text');
        Assert.AreEqual('E InvalidJsonType JSON tokens of type ''String'' are not supported by this implementation. token: ok "é" token stream: ok "é"', ReadAll('object', '"é"'), 'n-non-ascii-string');
        Assert.AreEqual('E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. token: ok ["é"] token stream: ok ["é"]', ReadAll('object', '["é"]'), 'n-non-ascii-array');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', C(65297)), 'n-non-ascii-number');
    end;

    [Test]
    procedure ReadFrom_BrokenObject_NonAscii()
    // CLAIM: a text that starts an object, does not read and holds characters outside ASCII.
    begin
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"x":é}'), 'b-value');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"é":1'), 'b-unclosed');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"x":"é'), 'b-unclosed-string');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"é" 1}'), 'b-missing-colon');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"x":' + C(65297) + '}'), 'b-digit');
        Assert.AreEqual('E InvalidJsonData The data does not represent a valid JSON token.', ReadAll('object', '{"x":abc}'), 'b-ascii-value');
    end;

    // Reads Src with JsonToken and with the type Kind names, each from the Text and from an InStream of its UTF-8 bytes. One outcome when all agree:
    // 'ok ' and the text written back, or 'E ' and the code and text of the error; else each outcome after the name of its call.
    local procedure ReadAll(Kind: Text; Src: Text): Text
    var
        First: Text;
        Result: Text;
    begin
        First := Outcome(Kind, Src, false);
        Result := First;
        AddCall(Result, First, Kind + ' stream', Outcome(Kind, Src, true));
        if Kind <> 'value' then begin
            AddCall(Result, First, 'token', Outcome('token', Src, false));
            AddCall(Result, First, 'token stream', Outcome('token', Src, true));
        end;
        exit(Result);
    end;

    local procedure AddCall(var Result: Text; First: Text; Call: Text; Next: Text)
    begin
        if Next <> First then
            Result += ' ' + Call + ': ' + Next;
    end;

    local procedure Outcome(Kind: Text; Src: Text; FromStream: Boolean): Text
    var
        Result: Text;
    begin
        if TryRead(Kind, Src, FromStream) then
            exit('ok ' + Written);
        Result := 'E ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        ClearLastError();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryRead(Kind: Text; Src: Text; FromStream: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        Stream: InStream;
        Out: OutStream;
        O: JsonObject;
        A: JsonArray;
        T: JsonToken;
        V: JsonValue;
    begin
        if FromStream then begin
            TempBlob.CreateOutStream(Out, TextEncoding::UTF8);
            Out.WriteText(Src);
            TempBlob.CreateInStream(Stream, TextEncoding::UTF8);
        end;
        case Kind of
            'object':
                begin
                    if FromStream then
                        O.ReadFrom(Stream)
                    else
                        O.ReadFrom(Src);
                    O.WriteTo(Written);
                end;
            'array':
                begin
                    if FromStream then
                        A.ReadFrom(Stream)
                    else
                        A.ReadFrom(Src);
                    A.WriteTo(Written);
                end;
            'token':
                begin
                    if FromStream then
                        T.ReadFrom(Stream)
                    else
                        T.ReadFrom(Src);
                    T.WriteTo(Written);
                end;
            else begin
                if FromStream then
                    V.ReadFrom(Stream)
                else
                    V.ReadFrom(Src);
                V.WriteTo(Written);
            end;
        end;
    end;

    // An object with every white space character before, between and behind its tokens.
    local procedure EveryWhiteSpace(): Text
    var
        Blanks: Text;
        Code: Integer;
    begin
        for Code := 9 to 13 do
            Blanks += C(Code);
        Blanks += C(32) + C(133) + C(160) + C(5760) + C(8232) + C(8233) + C(8239) + C(8287) + C(12288);
        for Code := 8192 to 8202 do
            Blanks += C(Code);
        exit(Blanks + '{' + Blanks + '"x"' + Blanks + ':' + Blanks + '1' + Blanks + ',' + Blanks + '"y"' + Blanks + ':' + Blanks + '[' + Blanks + '2' + Blanks + ',' + Blanks + '"z"' + Blanks + ']' + Blanks + '}' + Blanks);
    end;

    local procedure C(CharCode: Integer): Text
    var
        Char: Text[1];
    begin
        Char[1] := CharCode;
        exit(Char);
    end;
}
