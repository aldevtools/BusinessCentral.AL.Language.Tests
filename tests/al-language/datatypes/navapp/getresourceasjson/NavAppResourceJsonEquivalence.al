// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/navapp/navapp-getresourceasjson-method
// Scope: in-scope
// Fixtures used: none; the resources added here: session/res/jx (40 small files: j01 to j24 without j14, k01 to k17)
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
}
