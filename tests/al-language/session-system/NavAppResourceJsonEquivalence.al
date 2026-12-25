// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/navapp/navapp-getresourceasjson-method
// Scope: in-scope
// Fixtures used: none; the resources added here: session/res/jx (40 small files: j01 to j24 without j14, k01 to k17; the files with a name belong to the second probe below)
// local object: ids 93055 and 93056 are free in the whole tree (check-object-ids and the cross-PR check).
// Probe (al-runner PR 10804, follow-up of NavAppResourceListJson.al): is NavApp.GetResourceAsJson(Name[, Encoding]) the same as
//   JsonObject.ReadFrom(NavApp.GetResourceAsText(Name[, Encoding]))? Each cell reads one resource file both ways in a TryFunction and
//   compares the outcome (the written object, or the error code and text). 88 cells: 40 files without an encoding and with UTF8, and
//   UTF16, Windows and MSDos on some of them. The k files are the cells of the earlier draft PR 2271 (a blank or /* */ around a number or array,
//   and a mark with a blank or comment). A cell starts with `same:` when both routes end alike, `DIFFERENT` when they do not.
//   Facts (BC 27.5, 28.5 and 29.0 equal):
//   - Every failure of GetResourceAsJson is one error: InvalidJsonData "The data does not represent a valid JSON token." An object returns.
//   - ReadFrom of the same text gives that error too for: text that is not JSON (`abc`), a byte order mark in front (the text keeps it:
//     with an object, an array, text, or blanks only), a blank-only file, a UTF-16 file with a mark (FF FE) read with no encoding, UTF8
//     or UTF16, and a UTF-8 file (`{"x":1}`, with or without a mark) read as UTF16.
//   - ReadFrom gives another error, InvalidJsonType "JSON tokens of type '<T>' are not supported by this implementation.", when the text
//     is JSON but not an object: T is Array (`[1] x`, `[1,2]`, also with Windows and MSDos), Integer (`1 x`), String, Boolean, Null,
//     and Comment (`// c` and a new line before the object). GetResourceAsJson gives InvalidJsonData for all of these. The two calls are
//     NOT the same for these cells.
//   - Both calls return the same object for: text behind the object (`{"x":1} 2`, `{"x":1} // c`, `{"x":1}` and a block comment on the
//     next line), a repeated key (the last value wins: {"a":3,"b":2}), a trailing comma, single quotes, and a UTF-16 file read as UTF8
//     (the NUL characters stay in the names: {"\u0000x\u0000":1}), and the same UTF-16 file without a mark read as UTF16 ({"x":1}).
//   - Blanks and /* */ comments change no result: `42`, `42` + new line, `42 ` and `42 /* c */` give InvalidJsonType Integer from ReadFrom,
//     `/* c */ 42` and `/* c */ {"x":1}` give InvalidJsonType Comment, `[1,/* c */2]`, `[1,2] /* c */`, `[1,2]` and `[1,2]` + new line give Array;
//     GetResourceAsJson raises InvalidJsonData for all. `{"x":1} /* c */` is an object in both. A mark in front of an object, with a new line,
//     blanks, a comment after, inside or before the value, gives InvalidJsonData in both.
//   - An empty file cannot be packaged ("Resources cannot be zero-byte files", AL0866), so no cell holds one.
//   Measured with a standalone app on local BC 27.5, 28.5 and 29.0 (Linux, W1, en-US session) on 2026-12-15.
//   Second probe (al-runner issue 9817, PR 11811): shapes the 88 cells do not hold. The tests are named after the area, the files after the shape:
//   r- a repeated key, w- white space, z- a zero byte, o- an object outside strict JSON, c- characters outside ASCII, q- a key without quotes, n- no object,
//   b- an object that does not read, s- one value, u- UTF-16. json/AyJsonReadFromTolerant.al reads the same texts and more with ReadFrom of the JSON types from a
//   Text and an InStream; here GetResourceAsJson and JsonObject.ReadFrom(GetResourceAsText) read them. A Text that AL code builds cannot hold a zero byte, a
//   resource can, so ObjectCell, ArrayCell and ScalarCell read those files with JsonToken, JsonArray and JsonValue and from an InStream too, next to GetResourceAsJson. Facts:
//   - GetResourceAsJson reads an object as ReadFrom does, in every shape. For every other text it raises the one error above.
//   - A zero byte before, between and behind the tokens is skipped, from a Text and from an InStream; in a key or a text it stays; in a number or a word the text
//     is not JSON. So a UTF-16 file without a mark that is read as UTF-8 is an array, a number, a text or an object.
//   - Without an encoding GetResourceAsJson reads one character per byte (Windows-1252: the byte 80 is U+20AC), as GetResourceAsText does: the UTF-8 form of U+00E9 gives two characters.
//   Measured with a standalone app on local BC 28.5 (Linux, W1, en-US session) on 2026-12-25; 27.5 and 29.0 by the CI of the pull request.
//   Not measured: these files with Windows and MSDos, and with UTF16 other than one. An app holds at most 256 resource files (AL0861).
// BC versions: 27, 28, 29 by CI
codeunit 93055 "Resource Json Equivalence"
{
    procedure Reading(Name: Text; Enc: Integer): Text
    var
        TextRoute: Text;
        JsonRoute: Text;
    begin
        TextRoute := ViaText(Name, Enc);
        JsonRoute := ViaJson(Name, Enc);
        if TextRoute = JsonRoute then
            exit('same: ' + TextRoute);
        exit('DIFFERENT text: ' + TextRoute + ' json: ' + JsonRoute);
    end;

    local procedure ViaText(Name: Text; Enc: Integer): Text
    var
        J: JsonObject;
        R: Text;
    begin
        if TryText(Name, Enc, J) then begin
            J.WriteTo(R);
            exit('ok ' + R);
        end;
        R := 'E ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        ClearLastError();
        exit(R);
    end;

    local procedure ViaJson(Name: Text; Enc: Integer): Text
    var
        J: JsonObject;
        R: Text;
    begin
        if TryJson(Name, Enc, J) then begin
            J.WriteTo(R);
            exit('ok ' + R);
        end;
        R := 'E ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        ClearLastError();
        exit(R);
    end;

    [TryFunction]
    local procedure TryText(Name: Text; Enc: Integer; var J: JsonObject)
    var
        Txt: Text;
    begin
        case Enc of
            0:
                Txt := NavApp.GetResourceAsText(Name);
            1:
                Txt := NavApp.GetResourceAsText(Name, TextEncoding::UTF8);
            2:
                Txt := NavApp.GetResourceAsText(Name, TextEncoding::UTF16);
            3:
                Txt := NavApp.GetResourceAsText(Name, TextEncoding::Windows);
            4:
                Txt := NavApp.GetResourceAsText(Name, TextEncoding::MSDos);
        end;
        J.ReadFrom(Txt);
    end;

    [TryFunction]
    local procedure TryJson(Name: Text; Enc: Integer; var J: JsonObject)
    begin
        case Enc of
            0:
                J := NavApp.GetResourceAsJson(Name);
            1:
                J := NavApp.GetResourceAsJson(Name, TextEncoding::UTF8);
            2:
                J := NavApp.GetResourceAsJson(Name, TextEncoding::UTF16);
            3:
                J := NavApp.GetResourceAsJson(Name, TextEncoding::Windows);
            4:
                J := NavApp.GetResourceAsJson(Name, TextEncoding::MSDos);
        end;
    end;
}

codeunit 93056 "Resource Json Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Written: Text; // what the last successful read of ObjectCell, ArrayCell or ScalarCell wrote back

    local procedure Cell(Name: Text; Enc: Integer; Expected: Text)
    var
        Equiv: Codeunit "Resource Json Equivalence";
        Actual: Text;
    begin
        Actual := Equiv.Reading('jx/' + Name + '.json', Enc);
        if Actual <> Expected then
            Error('%1/%2 => %3', Name, Enc, Actual);
    end;

    [Test]
    procedure Equivalence_01()
    begin
        Cell('j01', 0, 'same: ok {"x":1}');
        Cell('j02', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j03', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Integer'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j04', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Comment'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j05', 0, 'same: ok {"x":1}');
        Cell('j06', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure Equivalence_02()
    begin
        Cell('j07', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j08', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j09', 0, 'same: ok {"a":3,"b":2}');
        Cell('j10', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j11', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''String'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j12', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Boolean'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure Equivalence_03()
    begin
        Cell('j13', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Null'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j15', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j16', 0, 'same: ok {"x":1}');
        Cell('j17', 0, 'same: ok {"x":1}');
        Cell('j18', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j19', 0, 'same: ok {"\u0000x\u0000":1}');
    end;

    [Test]
    procedure Equivalence_04()
    begin
        Cell('j20', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j21', 0, 'same: ok {"x":1}');
        Cell('j22', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j23', 0, 'same: ok {"x":1}');
        Cell('j24', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j01', 1, 'same: ok {"x":1}');
    end;

    [Test]
    procedure Equivalence_05()
    begin
        Cell('j02', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j03', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Integer'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j04', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Comment'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j05', 1, 'same: ok {"x":1}');
        Cell('j06', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j07', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure Equivalence_06()
    begin
        Cell('j08', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j09', 1, 'same: ok {"a":3,"b":2}');
        Cell('j10', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j11', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''String'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j12', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Boolean'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j13', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Null'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure Equivalence_07()
    begin
        Cell('j15', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j16', 1, 'same: ok {"x":1}');
        Cell('j17', 1, 'same: ok {"x":1}');
        Cell('j18', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j19', 1, 'same: ok {"\u0000x\u0000":1}');
        Cell('j20', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure Equivalence_08()
    begin
        Cell('j21', 1, 'same: ok {"x":1}');
        Cell('j22', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j23', 1, 'same: ok {"x":1}');
        Cell('j24', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j18', 2, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j19', 2, 'same: ok {"x":1}');
    end;

    [Test]
    procedure Equivalence_09()
    begin
        Cell('j20', 3, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j20', 4, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j21', 3, 'same: ok {"x":1}');
        Cell('j21', 4, 'same: ok {"x":1}');
        Cell('j21', 2, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('j22', 2, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure Equivalence_10()
    begin
        Cell('k01', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Integer'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k01', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Integer'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k02', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Integer'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k02', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Integer'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k03', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Integer'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k03', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Integer'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure Equivalence_11()
    begin
        Cell('k04', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Integer'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k04', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Integer'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k05', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Comment'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k05', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Comment'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k06', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k06', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure Equivalence_12()
    begin
        Cell('k07', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k07', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k08', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k08', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k09', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k09', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure Equivalence_13()
    begin
        Cell('k10', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k10', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k11', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k11', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k12', 0, 'same: ok {"x":1}');
        Cell('k12', 1, 'same: ok {"x":1}');
    end;

    [Test]
    procedure Equivalence_14()
    begin
        Cell('k13', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Comment'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k13', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Comment'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k14', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k14', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k15', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k15', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure Equivalence_15()
    begin
        Cell('k16', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k16', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k17', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('k17', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure GetResourceAsJson_RepeatedKey_MembersBetween()
    // CLAIM: a repeated key keeps its first place and takes the last value, whatever stands between: 2 and 10 members, a text, an object, an array, or true, null and a decimal.
    begin
        Cell('r-2-between', 0, 'same: ok {"a":4,"b":2,"c":3}');
        Cell('r-10-between', 0, 'same: ok {"a":11,"b":1,"c":2,"d":3,"e":4,"f":5,"g":6,"h":7,"i":8,"j":9,"k":10}');
        Cell('r-object-between', 0, 'same: ok {"a":3,"b":{"d":1}}');
    end;

    [Test]
    procedure GetResourceAsJson_RepeatedKey_Position()
    // CLAIM: the same when the repeated key is a middle or the last-but-one member, next to its first place, or followed by members.
    begin
        Cell('r-middle', 0, 'same: ok {"x":0,"a":3,"b":2,"y":4}');
        Cell('r-last-but-one', 0, 'same: ok {"x":0,"a":3,"b":2}');
    end;

    [Test]
    procedure GetResourceAsJson_RepeatedKey_ValuesOfOneKind()
    // CLAIM: the same for every kind of value; an object or array is replaced, not merged.
    begin
        Cell('r-object', 0, 'same: ok {"a":{"y":2},"b":2}');
    end;

    [Test]
    procedure GetResourceAsJson_RepeatedKey_ChangeOfKind()
    // CLAIM: the same when the later value is of another kind.
    begin
        Cell('r-number-text', 0, 'same: ok {"a":"x","b":2}');
        Cell('r-object-number', 0, 'same: ok {"a":1,"b":2}');
    end;

    [Test]
    procedure GetResourceAsJson_RepeatedKey_TwoKeys()
    // CLAIM: the same for two different repeated keys, one after the other, nested and crossed.
    begin
        Cell('r-two-crossed', 0, 'same: ok {"a":3,"b":4}');
    end;

    [Test]
    procedure GetResourceAsJson_RepeatedKey_ThreeTimes()
    // CLAIM: the same for a key that stands three times, with members between or next to each other.
    begin
        Cell('r-three-apart', 0, 'same: ok {"a":5,"b":2,"c":4}');
        Cell('r-three-adjacent-first', 0, 'same: ok {"a":4,"b":3}');
    end;

    [Test]
    procedure GetResourceAsJson_RepeatedKey_NestedObject()
    // CLAIM: the same in an object below the root, as a member, in an array, two levels down, and in both the root and the nested object.
    begin
        Cell('r-nested', 0, 'same: ok {"n":{"a":3,"b":2}}');
        Cell('r-nested-and-root', 0, 'same: ok {"a":{"b":3,"a":2},"b":2}');
    end;

    [Test]
    procedure GetResourceAsJson_RepeatedKey_OtherKind()
    // CLAIM: a text with a repeated key that is JSON of another kind than the variable gives the error of the kind: an array for a JsonObject.
    begin
        Cell('r-array-root', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure GetResourceAsJson_WhiteSpace_BeforeObject()
    // CLAIM: every white space character before the object is a blank; a zero-width space and an escape character are not.
    begin
        Cell('w-vertical-tab', 0, 'same: ok {"x":1}');
        Cell('w-form-feed', 0, 'same: ok {"x":1}');
        Cell('w-every-one', 1, 'same: ok {"x":1,"y":[2,"z"]}');
        Cell('w-zero-width-space', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure GetResourceAsJson_WhiteSpace_NoObjectBehind()
    // CLAIM: white space before an array, before text that is no JSON, and alone.
    begin
        Cell('w-vertical-tab-array', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('w-no-break-space-array', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('w-form-feed-only', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure GetResourceAsJson_WhiteSpace_InsideObject()
    // CLAIM: the same characters between the tokens of an object.
    begin
        Cell('w-in-colon-form-feed', 0, 'same: ok {"x":1}');
    end;

    [Test]
    procedure GetResourceAsJson_ZeroByte_AroundObject()
    // CLAIM: a zero byte before and behind an object is skipped.
    begin
        ObjectCell('z-before-object', 0, 'same: ok {"x":1}');
        ObjectCell('z-behind-object', 0, 'same: ok {"x":1}');
        ObjectCell('z-behind-object-text', 0, 'same: ok {"x":1}');
        ObjectCell('z-blank-before-object', 0, 'same: ok {"x":1}');
    end;

    [Test]
    procedure GetResourceAsJson_ZeroByte_NoObject()
    // CLAIM: a zero byte before and behind other texts, and alone.
    begin
        Cell('z-before-array', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('z-behind-array', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('z-behind-number', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Integer'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('z-behind-text', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('z-in-text', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('z-only', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure GetResourceAsJson_ZeroByte_RootArray()
    // CLAIM: zero bytes between the tokens of a text that is an array.
    begin
        ArrayCell('z-root-array', 'same: ok [1,"a"] json: E InvalidJsonData The data does not represent a valid JSON token.');
        ArrayCell('z-utf16be-array', 'same: ok [1] json: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure GetResourceAsJson_ZeroByte_RootValue()
    // CLAIM: zero bytes around a text that is one value.
    begin
        ScalarCell('s-text-zero', 0, 'same: ok "a" json: E InvalidJsonData The data does not represent a valid JSON token.');
        ScalarCell('s-number-zero', 0, 'same: ok 1 json: E InvalidJsonData The data does not represent a valid JSON token.');
        ScalarCell('s-boolean-zero', 0, 'same: ok true json: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure GetResourceAsJson_ZeroByte_Utf16WithoutMark()
    // CLAIM: a UTF-16 file without a mark, read as UTF-8: both byte orders, an object, an array, a number and a text.
    begin
        Cell('z-utf16-array', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('z-utf16-number', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Integer'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('z-utf16-text', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''String'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('z-utf16be-object', 0, 'same: ok {"\u0000x\u0000":1}');
        Cell('z-utf16be-array', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure GetResourceAsJson_ZeroByte_InsideObject()
    // CLAIM: a zero byte between the tokens of an object, in a number, a word, a key and a text.
    begin
        ObjectCell('z-in-open', 0, 'same: ok {"x":1}');
        ObjectCell('z-in-key-end', 0, 'same: ok {"x":1}');
        ObjectCell('z-in-colon', 0, 'same: ok {"x":1}');
        ObjectCell('z-in-value-end', 0, 'same: ok {"x":1}');
        ObjectCell('z-in-comma', 0, 'same: ok {"x":1,"y":2}');
        ObjectCell('z-in-number', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        ObjectCell('z-in-word', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        ObjectCell('z-in-key', 0, 'same: ok {"x\u0000y":1}');
        ObjectCell('z-in-string', 0, 'same: ok {"x":"a\u0000b"}');
        ObjectCell('z-in-unclosed', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure GetResourceAsJson_Object_ArrayElements()
    // CLAIM: empty elements of an array in the object.
    begin
        Cell('o-leading-comma', 0, 'same: ok {"a":[undefined,1]}');
        Cell('o-double-comma', 0, 'same: ok {"a":[1,undefined,2]}');
    end;

    [Test]
    procedure GetResourceAsJson_Object_Numbers()
    // CLAIM: numbers and words outside strict JSON as member values.
    begin
        Cell('o-infinity', 0, 'same: ok {"a":"Infinity"}');
        Cell('o-leading-zero-fraction', 0, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure GetResourceAsJson_Object_NumbersWithLeadingZero()
    // CLAIM: a whole number with leading zeros, also with digits that no octal number has, with a sign and an exponent.
    begin
        Cell('o-zero-ten', 0, 'same: ok {"a":8}');
    end;

    [Test]
    procedure GetResourceAsJson_Object_NumbersDeeper()
    // CLAIM: the same numbers and words in a nested object and in an array in it.
    begin
        Cell('o-deeper-members', 0, 'same: ok {"o":{"a":0.5,"b":5.0,"c":16,"d":-1.5,"e":"Infinity","f":undefined,"g":"Infinity","h":"-Infinity"}}');
    end;

    [Test]
    procedure GetResourceAsJson_Object_ControlCharactersInText()
    // CLAIM: raw control characters in a text, a key and a single-quoted text of the object.
    begin
        Cell('o-raw-tab', 0, 'same: ok {"a":"x\ty"}');
        Cell('o-raw-11-key', 0, 'same: ok {"a\u000bb":1}');
    end;

    [Test]
    procedure GetResourceAsJson_Object_Comments()
    // CLAIM: a line comment in the object: after the brace, a member, a comma and a colon, and one that a carriage return ends.
    begin
        Cell('o-comment-open', 0, 'same: ok {"a":1}');
        Cell('o-comment-return', 0, 'same: ok {"a":1}');
    end;

    [Test]
    procedure GetResourceAsJson_Encoding_OutsideAscii()
    // CLAIM: without an encoding the resource reads one character per byte (Windows-1252), with UTF8 as UTF-8.
    begin
        Cell('c-value', 0, 'same: ok {"x":"Ã©"}');
        Cell('c-value', 1, 'same: ok {"x":"é"}');
        Cell('c-key', 0, 'same: ok {"Ã©":1}');
        Cell('c-key', 1, 'same: ok {"é":1}');
        Cell('c-byte-a0-before', 0, 'same: ok {"x":1}');
        Cell('c-byte-80', 0, 'same: ok {"x":"€"}');
    end;

    [Test]
    procedure GetResourceAsJson_UnquotedKey()
    // CLAIM: which characters a key without quotes may hold.
    begin
        Cell('q-dollar', 0, 'same: ok {"$a$":1}');
        Cell('q-letter', 1, 'same: ok {"é":1}');
    end;

    [Test]
    procedure GetResourceAsJson_NoObject_OtherTexts()
    // CLAIM: a decimal, an empty array, an empty object and texts with characters outside ASCII.
    begin
        Cell('n-decimal', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Float'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('n-empty-array', 0, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('n-non-ascii-text', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('n-non-ascii-array', 1, 'DIFFERENT text: E InvalidJsonType JSON tokens of type ''Array'' are not supported by this implementation. json: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure GetResourceAsJson_BrokenObject_NonAscii()
    // CLAIM: a text that starts an object, does not read and holds characters outside ASCII.
    begin
        Cell('b-value', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('b-unclosed', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
        Cell('b-replacement-character', 1, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    [Test]
    procedure GetResourceAsJson_Utf16_EvenNumberOfBytes()
    // CLAIM: an even number of ASCII bytes read as UTF-16 is not JSON.
    begin
        Cell('u-even-bytes', 2, 'same: E InvalidJsonData The data does not represent a valid JSON token.');
    end;

    // Every reader of one text that starts an object: JsonObject and JsonToken, from the Text and from an InStream of the same file, and GetResourceAsJson.
    local procedure ObjectCell(Name: Text; Enc: Integer; Expected: Text)
    var
        Equiv: Codeunit "Resource Json Equivalence";
        First: Text;
        Actual: Text;
    begin
        First := Equiv.Reading('jx/' + Name + '.json', Enc);
        Actual := First;
        AddRoute(Actual, First, 'token', Outcome(TryToken(Name, Enc, false)));
        AddRoute(Actual, First, 'object stream', Outcome(TryObjectStream(Name)));
        AddRoute(Actual, First, 'token stream', Outcome(TryToken(Name, 1, true)));
        if Actual <> Expected then
            Error('%1 => %2', Name, Actual);
    end;

    // The same for a text that starts an array: JsonArray and JsonToken, from the Text and from an InStream of the same file, and GetResourceAsJson.
    local procedure ArrayCell(Name: Text; Expected: Text)
    var
        First: Text;
        Actual: Text;
    begin
        First := 'same: ' + Outcome(TryArray(Name, false));
        Actual := First;
        AddRoute(Actual, First, 'token', Outcome(TryToken(Name, 0, false)));
        AddRoute(Actual, First, 'array stream', Outcome(TryArray(Name, true)));
        AddRoute(Actual, First, 'token stream', Outcome(TryToken(Name, 1, true)));
        AddRoute(Actual, First, 'json', Outcome(TryJson(Name)));
        if Actual <> Expected then
            Error('%1 => %2', Name, Actual);
    end;

    // A text that is one value: JsonValue and JsonToken, from the Text and from an InStream of the same file, and GetResourceAsJson.
    local procedure ScalarCell(Name: Text; Enc: Integer; Expected: Text)
    var
        First: Text;
        Actual: Text;
    begin
        First := 'same: ' + Outcome(TryValue(Name, Enc, false));
        Actual := First;
        AddRoute(Actual, First, 'token', Outcome(TryToken(Name, Enc, false)));
        AddRoute(Actual, First, 'value stream', Outcome(TryValue(Name, 1, true)));
        AddRoute(Actual, First, 'token stream', Outcome(TryToken(Name, 1, true)));
        AddRoute(Actual, First, 'json', Outcome(TryJson(Name)));
        if Actual <> Expected then
            Error('%1 => %2', Name, Actual);
    end;

    local procedure AddRoute(var Actual: Text; First: Text; Route: Text; Result: Text)
    begin
        if 'same: ' + Result <> First then
            Actual += ' ' + Route + ': ' + Result;
    end;

    local procedure Outcome(Read: Boolean): Text
    var
        Result: Text;
    begin
        if Read then
            exit('ok ' + Written);
        Result := 'E ' + GetLastErrorCode() + ' ' + GetLastErrorText();
        ClearLastError();
        exit(Result);
    end;

    [TryFunction]
    local procedure TryJson(Name: Text)
    begin
        NavApp.GetResourceAsJson('jx/' + Name + '.json').WriteTo(Written);
    end;

    [TryFunction]
    local procedure TryObjectStream(Name: Text)
    var
        Stream: InStream;
        Object: JsonObject;
    begin
        NavApp.GetResource('jx/' + Name + '.json', Stream, TextEncoding::UTF8);
        Object.ReadFrom(Stream);
        Object.WriteTo(Written);
    end;

    [TryFunction]
    local procedure TryToken(Name: Text; Enc: Integer; FromStream: Boolean)
    var
        Stream: InStream;
        Token: JsonToken;
    begin
        if FromStream then begin
            NavApp.GetResource('jx/' + Name + '.json', Stream, TextEncoding::UTF8);
            Token.ReadFrom(Stream);
        end else
            if Enc = 1 then
                Token.ReadFrom(NavApp.GetResourceAsText('jx/' + Name + '.json', TextEncoding::UTF8))
            else
                Token.ReadFrom(NavApp.GetResourceAsText('jx/' + Name + '.json'));
        Token.WriteTo(Written);
    end;

    [TryFunction]
    local procedure TryArray(Name: Text; FromStream: Boolean)
    var
        Stream: InStream;
        Items: JsonArray;
    begin
        if FromStream then begin
            NavApp.GetResource('jx/' + Name + '.json', Stream, TextEncoding::UTF8);
            Items.ReadFrom(Stream);
        end else
            Items.ReadFrom(NavApp.GetResourceAsText('jx/' + Name + '.json'));
        Items.WriteTo(Written);
    end;

    [TryFunction]
    local procedure TryValue(Name: Text; Enc: Integer; FromStream: Boolean)
    var
        Stream: InStream;
        Item: JsonValue;
    begin
        if FromStream then begin
            NavApp.GetResource('jx/' + Name + '.json', Stream, TextEncoding::UTF8);
            Item.ReadFrom(Stream);
        end else
            if Enc = 1 then
                Item.ReadFrom(NavApp.GetResourceAsText('jx/' + Name + '.json', TextEncoding::UTF8))
            else
                Item.ReadFrom(NavApp.GetResourceAsText('jx/' + Name + '.json'));
        Item.WriteTo(Written);
    end;
}
