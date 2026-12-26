// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-format-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), ALTFixtureCleanup (codeunit 60019)
// Probe: written against BC 27.5, 28.5 and 29.0 (observed locally, confirmed by the corpus CI matrix); every literal asserted below is what BC produced.
// Facts: Format of a Variant holding a JsonObject, JsonArray, JsonToken or JsonValue, and of the typed values, with no format, format number 0, 1, 2 and 9:
//   0, 1 and 2 give the JSON text; 9 raises InvalidStandardFormat "Standard format number 9 does not exist for the type '<type>'." for every Json type.
//   JsonValue directly is pinned in Y44FormatJsonValue.al:231; the Is... flags of the Variant are observed too. Catchable (TryFunction).
// BC versions: 27, 28, 29

codeunit 97457 "SSX Format Variant Json"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryFmt(V: Variant; Std: Integer; var R: Text)
    begin
        R := Format(V, 0, Std);
    end;

    [TryFunction]
    local procedure TryFmtPlain(V: Variant; var R: Text)
    begin
        R := Format(V);
    end;

    local procedure Cell(var O: Codeunit "Probe Observer"; Name: Text; V: Variant; Std: Integer)
    var
        R: Text;
    begin
        ClearLastError();
        if TryFmt(V, Std, R) then
            O.Observe(Name + ' ' + Format(Std), 'ok|' + R)
        else
            O.Observe(Name + ' ' + Format(Std), 'err:' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure AllCells(var O: Codeunit "Probe Observer"; Name: Text; V: Variant)
    var
        R: Text;
    begin
        Cell(O, Name, V, 0);
        Cell(O, Name, V, 1);
        Cell(O, Name, V, 2);
        Cell(O, Name, V, 9);
        ClearLastError();
        if TryFmtPlain(V, R) then
            O.Observe(Name + ' plain', 'ok|' + R)
        else
            O.Observe(Name + ' plain', 'err:' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [Test]
    procedure Variant_JsonObject()
    var
        O: Codeunit "Probe Observer";
        JO: JsonObject;
        Empty: JsonObject;
        V: Variant;
    begin
        JO.Add('k', 1);
        V := JO;
        O.Observe('is JsonObject', Format(V.IsJsonObject()));
        O.Observe('is JsonArray', Format(V.IsJsonArray()));
        O.Observe('is JsonToken', Format(V.IsJsonToken()));
        O.Observe('is JsonValue', Format(V.IsJsonValue()));
        AllCells(O, 'object', V);
        V := Empty;
        AllCells(O, 'empty object', V);
        O.Expect('is JsonObject', 'Yes');
        O.Expect('is JsonArray', 'No');
        O.Expect('is JsonToken', 'No');
        O.Expect('is JsonValue', 'No');
        O.Expect('object 0', 'ok|{"k":1}');
        O.Expect('object 1', 'ok|{"k":1}');
        O.Expect('object 2', 'ok|{"k":1}');
        O.Expect('object 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonObject''.');
        O.Expect('object plain', 'ok|{"k":1}');
        O.Expect('empty object 0', 'ok|{}');
        O.Expect('empty object 1', 'ok|{}');
        O.Expect('empty object 2', 'ok|{}');
        O.Expect('empty object 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonObject''.');
        O.Expect('empty object plain', 'ok|{}');
        O.Verify();
    end;

    [Test]
    procedure Variant_JsonArray()
    var
        O: Codeunit "Probe Observer";
        JA: JsonArray;
        Empty: JsonArray;
        V: Variant;
    begin
        JA.Add(1);
        JA.Add('x');
        V := JA;
        O.Observe('is JsonObject', Format(V.IsJsonObject()));
        O.Observe('is JsonArray', Format(V.IsJsonArray()));
        O.Observe('is JsonToken', Format(V.IsJsonToken()));
        O.Observe('is JsonValue', Format(V.IsJsonValue()));
        AllCells(O, 'array', V);
        V := Empty;
        AllCells(O, 'empty array', V);
        O.Expect('is JsonObject', 'No');
        O.Expect('is JsonArray', 'Yes');
        O.Expect('is JsonToken', 'No');
        O.Expect('is JsonValue', 'No');
        O.Expect('array 0', 'ok|[1,"x"]');
        O.Expect('array 1', 'ok|[1,"x"]');
        O.Expect('array 2', 'ok|[1,"x"]');
        O.Expect('array 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonArray''.');
        O.Expect('array plain', 'ok|[1,"x"]');
        O.Expect('empty array 0', 'ok|[]');
        O.Expect('empty array 1', 'ok|[]');
        O.Expect('empty array 2', 'ok|[]');
        O.Expect('empty array 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonArray''.');
        O.Expect('empty array plain', 'ok|[]');
        O.Verify();
    end;

    [Test]
    procedure Variant_JsonToken()
    var
        O: Codeunit "Probe Observer";
        JO: JsonObject;
        JA: JsonArray;
        T: JsonToken;
        V: Variant;
    begin
        JO.Add('k', 1);
        T := JO.AsToken();
        V := T;
        O.Observe('is JsonObject', Format(V.IsJsonObject()));
        O.Observe('is JsonToken', Format(V.IsJsonToken()));
        AllCells(O, 'token of object', V);
        JA.Add(1);
        T := JA.AsToken();
        V := T;
        O.Observe('arr is JsonArray', Format(V.IsJsonArray()));
        O.Observe('arr is JsonToken', Format(V.IsJsonToken()));
        AllCells(O, 'token of array', V);
        JO.Get('k', T);
        V := T;
        O.Observe('val is JsonValue', Format(V.IsJsonValue()));
        O.Observe('val is JsonToken', Format(V.IsJsonToken()));
        AllCells(O, 'token of value', V);
        O.Expect('is JsonObject', 'No');
        O.Expect('is JsonToken', 'Yes');
        O.Expect('token of object 0', 'ok|{"k":1}');
        O.Expect('token of object 1', 'ok|{"k":1}');
        O.Expect('token of object 2', 'ok|{"k":1}');
        O.Expect('token of object 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonToken''.');
        O.Expect('token of object plain', 'ok|{"k":1}');
        O.Expect('arr is JsonArray', 'No');
        O.Expect('arr is JsonToken', 'Yes');
        O.Expect('token of array 0', 'ok|[1]');
        O.Expect('token of array 1', 'ok|[1]');
        O.Expect('token of array 2', 'ok|[1]');
        O.Expect('token of array 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonToken''.');
        O.Expect('token of array plain', 'ok|[1]');
        O.Expect('val is JsonValue', 'No');
        O.Expect('val is JsonToken', 'Yes');
        O.Expect('token of value 0', 'ok|1');
        O.Expect('token of value 1', 'ok|1');
        O.Expect('token of value 2', 'ok|1');
        O.Expect('token of value 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonToken''.');
        O.Expect('token of value plain', 'ok|1');
        O.Verify();
    end;

    [Test]
    procedure Variant_JsonValue()
    var
        O: Codeunit "Probe Observer";
        JV: JsonValue;
        V: Variant;
    begin
        JV.SetValue(42);
        V := JV;
        O.Observe('is JsonValue', Format(V.IsJsonValue()));
        O.Observe('is JsonToken', Format(V.IsJsonToken()));
        AllCells(O, 'value', V);
        JV.SetValue('x');
        V := JV;
        AllCells(O, 'text value', V);
        O.Expect('is JsonValue', 'Yes');
        O.Expect('is JsonToken', 'No');
        O.Expect('value 0', 'ok|42');
        O.Expect('value 1', 'ok|42');
        O.Expect('value 2', 'ok|42');
        O.Expect('value 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonValue''.');
        O.Expect('value plain', 'ok|42');
        O.Expect('text value 0', 'ok|"x"');
        O.Expect('text value 1', 'ok|"x"');
        O.Expect('text value 2', 'ok|"x"');
        O.Expect('text value 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonValue''.');
        O.Expect('text value plain', 'ok|"x"');
        O.Verify();
    end;

    [TryFunction]
    local procedure TryObj(J: JsonObject; Std: Integer; var R: Text)
    begin
        R := Format(J, 0, Std);
    end;

    [TryFunction]
    local procedure TryArr(J: JsonArray; Std: Integer; var R: Text)
    begin
        R := Format(J, 0, Std);
    end;

    [TryFunction]
    local procedure TryTok(J: JsonToken; Std: Integer; var R: Text)
    begin
        R := Format(J, 0, Std);
    end;

    [Test]
    procedure Direct_JsonTypes()
    var
        O: Codeunit "Probe Observer";
        JO: JsonObject;
        JA: JsonArray;
        T: JsonToken;
        R: Text;
        Std: Integer;
        Stds: List of [Integer];
    begin
        Stds.Add(0);
        Stds.Add(1);
        Stds.Add(2);
        Stds.Add(9);
        JO.Add('k', 1);
        JA.Add(1);
        T := JO.AsToken();
        foreach Std in Stds do begin
            ClearLastError();
            R := '';
            if TryObj(JO, Std, R) then
                O.Observe('direct object ' + Format(Std), 'ok|' + R)
            else
                O.Observe('direct object ' + Format(Std), 'err:' + GetLastErrorCode() + '|' + GetLastErrorText());
            ClearLastError();
            R := '';
            if TryArr(JA, Std, R) then
                O.Observe('direct array ' + Format(Std), 'ok|' + R)
            else
                O.Observe('direct array ' + Format(Std), 'err:' + GetLastErrorCode() + '|' + GetLastErrorText());
            ClearLastError();
            R := '';
            if TryTok(T, Std, R) then
                O.Observe('direct token ' + Format(Std), 'ok|' + R)
            else
                O.Observe('direct token ' + Format(Std), 'err:' + GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        O.Expect('direct object 0', 'ok|{"k":1}');
        O.Expect('direct array 0', 'ok|[1]');
        O.Expect('direct token 0', 'ok|{"k":1}');
        O.Expect('direct object 1', 'ok|{"k":1}');
        O.Expect('direct array 1', 'ok|[1]');
        O.Expect('direct token 1', 'ok|{"k":1}');
        O.Expect('direct object 2', 'ok|{"k":1}');
        O.Expect('direct array 2', 'ok|[1]');
        O.Expect('direct token 2', 'ok|{"k":1}');
        O.Expect('direct object 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonObject''.');
        O.Expect('direct array 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonArray''.');
        O.Expect('direct token 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonToken''.');
        O.Verify();
    end;

    // From here on: Format of the four Json types with any content, any format number, a length and a format string. Observed on a local BC 28.5; other versions by the corpus CI.
    // Facts: 0, 1 and 2 give the text of WriteTo, also for an undefined value (undefined) and an infinite number ("Infinity"), alone or inside an
    //   object or array. Every other number raises InvalidStandardFormat, which names the declared type, or Variant for a Variant (9: the held type).
    //   A length cuts the text and, when positive, pads it on the right. A format string is not read at all, and then neither is the length.
    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
    end;

    [TryFunction]
    local procedure TryVal(J: JsonValue; Std: Integer; var R: Text)
    begin
        R := Format(J, 0, Std);
    end;

    local procedure ErrorShown(): Text
    begin
        exit('err:' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure ErrorCode(Shown: Text): Text
    begin
        exit(Shown.Split('|').Get(1));
    end;

    local procedure ValText(J: JsonValue; Std: Integer): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryVal(J, Std, R) then
            exit(R);
        exit(ErrorShown());
    end;

    local procedure TokText(J: JsonToken; Std: Integer): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryTok(J, Std, R) then
            exit(R);
        exit(ErrorShown());
    end;

    local procedure ObjText(J: JsonObject; Std: Integer): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryObj(J, Std, R) then
            exit(R);
        exit(ErrorShown());
    end;

    local procedure ArrText(J: JsonArray; Std: Integer): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryArr(J, Std, R) then
            exit(R);
        exit(ErrorShown());
    end;

    local procedure VariantText(V: Variant; Std: Integer): Text
    var
        R: Text;
    begin
        ClearLastError();
        if TryFmt(V, Std, R) then
            exit(R);
        exit(ErrorShown());
    end;

    local procedure ValCells(var O: Codeunit "Probe Observer"; Name: Text; J: JsonValue)
    begin
        O.Observe(Name, Format(J) + ' ' + ValText(J, 0) + ' ' + ValText(J, 1) + ' ' + ValText(J, 2) + ' ' + ErrorCode(ValText(J, 9)));
    end;

    local procedure TokCells(var O: Codeunit "Probe Observer"; Name: Text; J: JsonToken)
    begin
        O.Observe(Name, Format(J) + ' ' + TokText(J, 0) + ' ' + TokText(J, 1) + ' ' + TokText(J, 2) + ' ' + ErrorCode(TokText(J, 9)));
    end;

    local procedure ObjCells(var O: Codeunit "Probe Observer"; Name: Text; J: JsonObject)
    begin
        O.Observe(Name, Format(J) + ' ' + ObjText(J, 0) + ' ' + ObjText(J, 1) + ' ' + ObjText(J, 2) + ' ' + ErrorCode(ObjText(J, 9)));
    end;

    local procedure ArrCells(var O: Codeunit "Probe Observer"; Name: Text; J: JsonArray)
    begin
        O.Observe(Name, Format(J) + ' ' + ArrText(J, 0) + ' ' + ArrText(J, 1) + ' ' + ArrText(J, 2) + ' ' + ErrorCode(ArrText(J, 9)));
    end;

    local procedure TokOf(Txt: Text) T: JsonToken
    begin
        T.ReadFrom(Txt);
    end;

    local procedure ObjOf(Txt: Text) J: JsonObject
    begin
        J.ReadFrom(Txt);
    end;

    local procedure ArrOf(Txt: Text) J: JsonArray
    begin
        J.ReadFrom(Txt);
    end;

    local procedure Undefined() J: JsonValue
    begin
        J.SetValueToUndefined();
    end;

    [Test]
    procedure Format_UndefinedJsonValue_EverySource_GivesUndefined()
    // CLAIM: Format of an undefined JsonValue is undefined, however the value got there.
    var
        O: Codeunit "Probe Observer";
        V: JsonValue;
        W: JsonValue;
        J: JsonObject;
        A: JsonArray;
        T: JsonToken;
    begin
        Initialize();
        V.SetValueToUndefined();
        ValCells(O, 'set', V);
        V.SetValue(5);
        V.SetValueToUndefined();
        ValCells(O, 'set after a value', V);
        Clear(V);
        V.ReadFrom('undefined');
        ValCells(O, 'read', V);
        ValCells(O, 'read by a token', TokOf('undefined').AsValue());
        A.ReadFrom('[,1]');
        A.Get(0, T);
        ValCells(O, 'empty element', T.AsValue());
        J.Add('u', Undefined());
        J.Get('u', T);
        ValCells(O, 'member', T.AsValue());
        W := V;
        ValCells(O, 'assigned', W);
        ValCells(O, 'clone', V.Clone().AsValue());
        ValCells(O, 'returned', Undefined());
        V.SetValueToNull();
        ValCells(O, 'null after it', V);
        O.Expect('set', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Expect('set after a value', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Expect('read', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Expect('read by a token', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Expect('empty element', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Expect('member', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Expect('assigned', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Expect('clone', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Expect('returned', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Expect('null after it', 'null null null null err:InvalidStandardFormat');
        O.Verify();
    end;

    [Test]
    procedure Format_UndefinedJsonToken_EverySource_GivesUndefined()
    // CLAIM: Format of a JsonToken that holds an undefined value is undefined, however the token got it.
    var
        O: Codeunit "Probe Observer";
        J: JsonObject;
        A: JsonArray;
        T: JsonToken;
        T2: JsonToken;
    begin
        Initialize();
        TokCells(O, 'as token', Undefined().AsToken());
        TokCells(O, 'read', TokOf('undefined'));
        A.ReadFrom('[,1]');
        A.Get(0, T);
        TokCells(O, 'empty element', T);
        Clear(A);
        A.Add(Undefined());
        A.Get(0, T);
        TokCells(O, 'added element', T);
        J.Add('u', Undefined());
        J.Get('u', T);
        TokCells(O, 'member', T);
        J.SelectToken('u', T);
        TokCells(O, 'selected', T);
        T2 := T;
        TokCells(O, 'assigned', T2);
        TokCells(O, 'clone', T.Clone());
        foreach T in A do
            TokCells(O, 'foreach', T);
        O.Expect('as token', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Expect('read', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Expect('empty element', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Expect('added element', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Expect('member', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Expect('selected', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Expect('assigned', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Expect('clone', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Expect('foreach', 'undefined undefined undefined undefined err:InvalidStandardFormat');
        O.Verify();
    end;

    [Test]
    procedure Format_JsonContainer_UndefinedInside_GivesWriteToText()
    // CLAIM: Format of an object or array writes an undefined member as undefined.
    var
        O: Codeunit "Probe Observer";
        J: JsonObject;
        A: JsonArray;
    begin
        Initialize();
        J.Add('u', Undefined());
        ObjCells(O, 'object', J);
        TokCells(O, 'token of object', J.AsToken());
        A.Add(Undefined());
        ArrCells(O, 'array', A);
        TokCells(O, 'token of array', A.AsToken());
        ObjCells(O, 'nested object', ObjOf('{"a":[,1],"b":{"c":[1,,2]}}'));
        ArrCells(O, 'nested array', ArrOf('[,null,"x",{"a":[,]}]'));
        O.Expect('object', '{"u":undefined} {"u":undefined} {"u":undefined} {"u":undefined} err:InvalidStandardFormat');
        O.Expect('token of object', '{"u":undefined} {"u":undefined} {"u":undefined} {"u":undefined} err:InvalidStandardFormat');
        O.Expect('array', '[undefined] [undefined] [undefined] [undefined] err:InvalidStandardFormat');
        O.Expect('token of array', '[undefined] [undefined] [undefined] [undefined] err:InvalidStandardFormat');
        O.Expect('nested object', '{"a":[undefined,1],"b":{"c":[1,undefined,2]}} {"a":[undefined,1],"b":{"c":[1,undefined,2]}} {"a":[undefined,1],"b":{"c":[1,undefined,2]}} {"a":[undefined,1],"b":{"c":[1,undefined,2]}} err:InvalidStandardFormat');
        O.Expect('nested array', '[undefined,null,"x",{"a":[undefined]}] [undefined,null,"x",{"a":[undefined]}] [undefined,null,"x",{"a":[undefined]}] [undefined,null,"x",{"a":[undefined]}] err:InvalidStandardFormat');
        O.Verify();
    end;

    [Test]
    procedure Format_JsonTypes_InfiniteNumber_GivesQuotedName()
    // CLAIM: Format writes an infinite number and NaN as WriteTo does, in quotes.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        ValCells(O, 'value inf', TokOf('Infinity').AsValue());
        TokCells(O, 'token inf', TokOf('Infinity'));
        ObjCells(O, 'object inf', ObjOf('{"a":Infinity}'));
        ArrCells(O, 'array inf', ArrOf('[Infinity,1]'));
        ValCells(O, 'value neginf', TokOf('-Infinity').AsValue());
        TokCells(O, 'token neginf', TokOf('-Infinity'));
        ObjCells(O, 'object neginf', ObjOf('{"a":-Infinity}'));
        ArrCells(O, 'array neginf', ArrOf('[-Infinity,1]'));
        ValCells(O, 'value nan', TokOf('NaN').AsValue());
        TokCells(O, 'token nan', TokOf('NaN'));
        ObjCells(O, 'object nan', ObjOf('{"a":NaN}'));
        ArrCells(O, 'array nan', ArrOf('[NaN,1]'));
        O.Expect('value inf', '"Infinity" "Infinity" "Infinity" "Infinity" err:InvalidStandardFormat');
        O.Expect('token inf', '"Infinity" "Infinity" "Infinity" "Infinity" err:InvalidStandardFormat');
        O.Expect('object inf', '{"a":"Infinity"} {"a":"Infinity"} {"a":"Infinity"} {"a":"Infinity"} err:InvalidStandardFormat');
        O.Expect('array inf', '["Infinity",1] ["Infinity",1] ["Infinity",1] ["Infinity",1] err:InvalidStandardFormat');
        O.Expect('value neginf', '"-Infinity" "-Infinity" "-Infinity" "-Infinity" err:InvalidStandardFormat');
        O.Expect('token neginf', '"-Infinity" "-Infinity" "-Infinity" "-Infinity" err:InvalidStandardFormat');
        O.Expect('object neginf', '{"a":"-Infinity"} {"a":"-Infinity"} {"a":"-Infinity"} {"a":"-Infinity"} err:InvalidStandardFormat');
        O.Expect('array neginf', '["-Infinity",1] ["-Infinity",1] ["-Infinity",1] ["-Infinity",1] err:InvalidStandardFormat');
        O.Expect('value nan', '"NaN" "NaN" "NaN" "NaN" err:InvalidStandardFormat');
        O.Expect('token nan', '"NaN" "NaN" "NaN" "NaN" err:InvalidStandardFormat');
        O.Expect('object nan', '{"a":"NaN"} {"a":"NaN"} {"a":"NaN"} {"a":"NaN"} err:InvalidStandardFormat');
        O.Expect('array nan', '["NaN",1] ["NaN",1] ["NaN",1] ["NaN",1] err:InvalidStandardFormat');
        O.Verify();
    end;

    [Test]
    procedure Format_JsonToken_ReadScalar_Numbers_GivesWriteToText()
    // CLAIM: Format of a JsonToken that holds a value read from a text gives the WriteTo text of the value.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        TokCells(O, '1', TokOf('1'));
        TokCells(O, '-7', TokOf('-7'));
        TokCells(O, '0', TokOf('0'));
        TokCells(O, '-0', TokOf('-0'));
        TokCells(O, '1.5', TokOf('1.5'));
        TokCells(O, '-1.5', TokOf('-1.5'));
        TokCells(O, '0.10', TokOf('0.10'));
        TokCells(O, '1.0', TokOf('1.0'));
        TokCells(O, '-0.0', TokOf('-0.0'));
        TokCells(O, '1e2', TokOf('1e2'));
        TokCells(O, '1E400', TokOf('1E400'));
        TokCells(O, '1e-7', TokOf('1e-7'));
        TokCells(O, '12345678901234567890', TokOf('12345678901234567890'));
        TokCells(O, '123456789012345678901234567890', TokOf('123456789012345678901234567890'));
        TokCells(O, '9007199254740993', TokOf('9007199254740993'));
        TokCells(O, '0.1234567890123456789012', TokOf('0.1234567890123456789012'));
        O.Expect('1', '1 1 1 1 err:InvalidStandardFormat');
        O.Expect('-7', '-7 -7 -7 -7 err:InvalidStandardFormat');
        O.Expect('0', '0 0 0 0 err:InvalidStandardFormat');
        O.Expect('-0', '0 0 0 0 err:InvalidStandardFormat');
        O.Expect('1.5', '1.5 1.5 1.5 1.5 err:InvalidStandardFormat');
        O.Expect('-1.5', '-1.5 -1.5 -1.5 -1.5 err:InvalidStandardFormat');
        O.Expect('0.10', '0.1 0.1 0.1 0.1 err:InvalidStandardFormat');
        O.Expect('1.0', '1.0 1.0 1.0 1.0 err:InvalidStandardFormat');
        O.Expect('-0.0', '-0.0 -0.0 -0.0 -0.0 err:InvalidStandardFormat');
        O.Expect('1e2', '100.0 100.0 100.0 100.0 err:InvalidStandardFormat');
        O.Expect('1E400', '"Infinity" "Infinity" "Infinity" "Infinity" err:InvalidStandardFormat');
        O.Expect('1e-7', '1E-07 1E-07 1E-07 1E-07 err:InvalidStandardFormat');
        O.Expect('12345678901234567890', '12345678901234567890 12345678901234567890 12345678901234567890 12345678901234567890 err:InvalidStandardFormat');
        O.Expect('123456789012345678901234567890', '123456789012345678901234567890 123456789012345678901234567890 123456789012345678901234567890 123456789012345678901234567890 err:InvalidStandardFormat');
        O.Expect('9007199254740993', '9007199254740993 9007199254740993 9007199254740993 9007199254740993 err:InvalidStandardFormat');
        O.Expect('0.1234567890123456789012', '0.12345678901234568 0.12345678901234568 0.12345678901234568 0.12345678901234568 err:InvalidStandardFormat');
        O.Verify();
    end;

    [Test]
    procedure Format_JsonToken_ReadScalar_Texts_GivesWriteToText()
    // CLAIM: Format of a JsonToken that holds a value read from a text gives the WriteTo text of the value.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        TokCells(O, 'true', TokOf('true'));
        TokCells(O, 'false', TokOf('false'));
        TokCells(O, 'null', TokOf('null'));
        TokCells(O, '""', TokOf('""'));
        TokCells(O, '"x"', TokOf('"x"'));
        TokCells(O, '"a\"b\\c\/d"', TokOf('"a\"b\\c\/d"'));
        TokCells(O, '"\u00e9\u0001\n\t"', TokOf('"\u00e9\u0001\n\t"'));
        TokCells(O, '''single''', TokOf('''single'''));
        TokCells(O, '"2024-03-15"', TokOf('"2024-03-15"'));
        TokCells(O, '"2024-03-15T14:30:15.123Z"', TokOf('"2024-03-15T14:30:15.123Z"'));
        TokCells(O, '"2024-03-15T14:30:15+02:00"', TokOf('"2024-03-15T14:30:15+02:00"'));
        TokCells(O, '"14:30:15"', TokOf('"14:30:15"'));
        TokCells(O, '"undefined"', TokOf('"undefined"'));
        TokCells(O, '"Infinity"', TokOf('"Infinity"'));
        O.Expect('true', 'true true true true err:InvalidStandardFormat');
        O.Expect('false', 'false false false false err:InvalidStandardFormat');
        O.Expect('null', 'null null null null err:InvalidStandardFormat');
        O.Expect('""', '"" "" "" "" err:InvalidStandardFormat');
        O.Expect('"x"', '"x" "x" "x" "x" err:InvalidStandardFormat');
        O.Expect('"a\"b\\c\/d"', '"a\"b\\c/d" "a\"b\\c/d" "a\"b\\c/d" "a\"b\\c/d" err:InvalidStandardFormat');
        O.Expect('"\u00e9\u0001\n\t"', '"é\u0001\n\t" "é\u0001\n\t" "é\u0001\n\t" "é\u0001\n\t" err:InvalidStandardFormat');
        O.Expect('''single''', '"single" "single" "single" "single" err:InvalidStandardFormat');
        O.Expect('"2024-03-15"', '"2024-03-15" "2024-03-15" "2024-03-15" "2024-03-15" err:InvalidStandardFormat');
        O.Expect('"2024-03-15T14:30:15.123Z"', '"2024-03-15T14:30:15.123Z" "2024-03-15T14:30:15.123Z" "2024-03-15T14:30:15.123Z" "2024-03-15T14:30:15.123Z" err:InvalidStandardFormat');
        O.Expect('"2024-03-15T14:30:15+02:00"', '"2024-03-15T14:30:15+02:00" "2024-03-15T14:30:15+02:00" "2024-03-15T14:30:15+02:00" "2024-03-15T14:30:15+02:00" err:InvalidStandardFormat');
        O.Expect('"14:30:15"', '"14:30:15" "14:30:15" "14:30:15" "14:30:15" err:InvalidStandardFormat');
        O.Expect('"undefined"', '"undefined" "undefined" "undefined" "undefined" err:InvalidStandardFormat');
        O.Expect('"Infinity"', '"Infinity" "Infinity" "Infinity" "Infinity" err:InvalidStandardFormat');
        O.Verify();
    end;

    [Test]
    procedure Format_JsonToken_SetScalar_GivesWriteToText()
    // CLAIM: Format of a JsonToken from JsonValue.SetValue of each type gives the WriteTo text of the value.
    var
        O: Codeunit "Probe Observer";
        V: JsonValue;
        Ch: Char;
        By: Byte;
        Du: Duration;
        Op: Option a,b,c,d;
    begin
        Initialize();
        Ch := 'A';
        By := 7;
        Du := 1234567;
        Op := Op::d;
        V.SetValue(42);
        TokCells(O, 'integer', V.AsToken());
        V.SetValue(9007199254740993L);
        TokCells(O, 'biginteger', V.AsToken());
        V.SetValue(12.50);
        TokCells(O, 'decimal', V.AsToken());
        V.SetValue(1234567.89);
        TokCells(O, 'large decimal', V.AsToken());
        V.SetValue(true);
        TokCells(O, 'boolean', V.AsToken());
        V.SetValue('He "x"');
        TokCells(O, 'text', V.AsToken());
        V.SetValue(Ch);
        TokCells(O, 'char', V.AsToken());
        V.SetValue(20240315D);
        TokCells(O, 'date', V.AsToken());
        V.SetValue(143015.123T);
        TokCells(O, 'time', V.AsToken());
        V.SetValue(CreateDateTime(20240315D, 143015.123T));
        TokCells(O, 'datetime', V.AsToken());
        V.SetValue(Du);
        TokCells(O, 'duration', V.AsToken());
        V.SetValue(0D);
        TokCells(O, '0D', V.AsToken());
        V.SetValue(0T);
        TokCells(O, '0T', V.AsToken());
        V.SetValue(0DT);
        TokCells(O, '0DT', V.AsToken());
        V.SetValue(By);
        TokCells(O, 'byte', V.AsToken());
        V.SetValue(Op);
        TokCells(O, 'option', V.AsToken());
        O.Expect('integer', '42 42 42 42 err:InvalidStandardFormat');
        O.Expect('biginteger', '9007199254740993 9007199254740993 9007199254740993 9007199254740993 err:InvalidStandardFormat');
        O.Expect('decimal', '12.50 12.50 12.50 12.50 err:InvalidStandardFormat');
        O.Expect('large decimal', '1234567.89 1234567.89 1234567.89 1234567.89 err:InvalidStandardFormat');
        O.Expect('boolean', 'true true true true err:InvalidStandardFormat');
        O.Expect('text', '"He \"x\"" "He \"x\"" "He \"x\"" "He \"x\"" err:InvalidStandardFormat');
        O.Expect('char', '65 65 65 65 err:InvalidStandardFormat');
        O.Expect('date', '"2024-03-15" "2024-03-15" "2024-03-15" "2024-03-15" err:InvalidStandardFormat');
        O.Expect('time', '"14:30:15.123" "14:30:15.123" "14:30:15.123" "14:30:15.123" err:InvalidStandardFormat');
        O.Expect('datetime', '"2024-03-15T14:30:15.1230000Z" "2024-03-15T14:30:15.1230000Z" "2024-03-15T14:30:15.1230000Z" "2024-03-15T14:30:15.1230000Z" err:InvalidStandardFormat');
        O.Expect('duration', '1234567 1234567 1234567 1234567 err:InvalidStandardFormat');
        O.Expect('0D', '"0001-01-01" "0001-01-01" "0001-01-01" "0001-01-01" err:InvalidStandardFormat');
        O.Expect('0T', '"00:00:00" "00:00:00" "00:00:00" "00:00:00" err:InvalidStandardFormat');
        O.Expect('0DT', '"0001-01-01T00:00:00.0000000" "0001-01-01T00:00:00.0000000" "0001-01-01T00:00:00.0000000" "0001-01-01T00:00:00.0000000" err:InvalidStandardFormat');
        O.Expect('byte', '7 7 7 7 err:InvalidStandardFormat');
        O.Expect('option', '3 3 3 3 err:InvalidStandardFormat');
        O.Verify();
    end;

    local procedure Numbers() Result: List of [Integer]
    var
        Std: Integer;
    begin
        for Std := 3 to 10 do
            Result.Add(Std);
        Result.Add(-1);
    end;

    [Test]
    procedure Format_JsonValueAndToken_OtherNumber_Throws()
    // CLAIM: every format number but 0, 1 and 2 raises for a JsonValue and a JsonToken, whatever they hold.
    var
        O: Codeunit "Probe Observer";
        V: JsonValue;
        T: JsonToken;
        Std: Integer;
    begin
        Initialize();
        foreach Std in Numbers() do begin
            O.Observe('undefined value ' + Format(Std), ValText(Undefined(), Std));
            O.Observe('value ' + Format(Std), ValText(TokOf('1.5').AsValue(), Std));
            O.Observe('unused value ' + Format(Std), ValText(V, Std));
            O.Observe('undefined token ' + Format(Std), TokText(TokOf('undefined'), Std));
            O.Observe('token ' + Format(Std), TokText(TokOf('"x"'), Std));
            O.Observe('unused token ' + Format(Std), TokText(T, Std));
        end;
        O.Expect('undefined value 3', 'err:InvalidStandardFormat|Standard format number 3 does not exist for the type ''JsonValue''.');
        O.Expect('value 3', 'err:InvalidStandardFormat|Standard format number 3 does not exist for the type ''JsonValue''.');
        O.Expect('unused value 3', 'err:InvalidStandardFormat|Standard format number 3 does not exist for the type ''JsonValue''.');
        O.Expect('undefined token 3', 'err:InvalidStandardFormat|Standard format number 3 does not exist for the type ''JsonToken''.');
        O.Expect('token 3', 'err:InvalidStandardFormat|Standard format number 3 does not exist for the type ''JsonToken''.');
        O.Expect('unused token 3', 'err:InvalidStandardFormat|Standard format number 3 does not exist for the type ''JsonToken''.');
        O.Expect('undefined value 4', 'err:InvalidStandardFormat|Standard format number 4 does not exist for the type ''JsonValue''.');
        O.Expect('value 4', 'err:InvalidStandardFormat|Standard format number 4 does not exist for the type ''JsonValue''.');
        O.Expect('unused value 4', 'err:InvalidStandardFormat|Standard format number 4 does not exist for the type ''JsonValue''.');
        O.Expect('undefined token 4', 'err:InvalidStandardFormat|Standard format number 4 does not exist for the type ''JsonToken''.');
        O.Expect('token 4', 'err:InvalidStandardFormat|Standard format number 4 does not exist for the type ''JsonToken''.');
        O.Expect('unused token 4', 'err:InvalidStandardFormat|Standard format number 4 does not exist for the type ''JsonToken''.');
        O.Expect('undefined value 5', 'err:InvalidStandardFormat|Standard format number 5 does not exist for the type ''JsonValue''.');
        O.Expect('value 5', 'err:InvalidStandardFormat|Standard format number 5 does not exist for the type ''JsonValue''.');
        O.Expect('unused value 5', 'err:InvalidStandardFormat|Standard format number 5 does not exist for the type ''JsonValue''.');
        O.Expect('undefined token 5', 'err:InvalidStandardFormat|Standard format number 5 does not exist for the type ''JsonToken''.');
        O.Expect('token 5', 'err:InvalidStandardFormat|Standard format number 5 does not exist for the type ''JsonToken''.');
        O.Expect('unused token 5', 'err:InvalidStandardFormat|Standard format number 5 does not exist for the type ''JsonToken''.');
        O.Expect('undefined value 6', 'err:InvalidStandardFormat|Standard format number 6 does not exist for the type ''JsonValue''.');
        O.Expect('value 6', 'err:InvalidStandardFormat|Standard format number 6 does not exist for the type ''JsonValue''.');
        O.Expect('unused value 6', 'err:InvalidStandardFormat|Standard format number 6 does not exist for the type ''JsonValue''.');
        O.Expect('undefined token 6', 'err:InvalidStandardFormat|Standard format number 6 does not exist for the type ''JsonToken''.');
        O.Expect('token 6', 'err:InvalidStandardFormat|Standard format number 6 does not exist for the type ''JsonToken''.');
        O.Expect('unused token 6', 'err:InvalidStandardFormat|Standard format number 6 does not exist for the type ''JsonToken''.');
        O.Expect('undefined value 7', 'err:InvalidStandardFormat|Standard format number 7 does not exist for the type ''JsonValue''.');
        O.Expect('value 7', 'err:InvalidStandardFormat|Standard format number 7 does not exist for the type ''JsonValue''.');
        O.Expect('unused value 7', 'err:InvalidStandardFormat|Standard format number 7 does not exist for the type ''JsonValue''.');
        O.Expect('undefined token 7', 'err:InvalidStandardFormat|Standard format number 7 does not exist for the type ''JsonToken''.');
        O.Expect('token 7', 'err:InvalidStandardFormat|Standard format number 7 does not exist for the type ''JsonToken''.');
        O.Expect('unused token 7', 'err:InvalidStandardFormat|Standard format number 7 does not exist for the type ''JsonToken''.');
        O.Expect('undefined value 8', 'err:InvalidStandardFormat|Standard format number 8 does not exist for the type ''JsonValue''.');
        O.Expect('value 8', 'err:InvalidStandardFormat|Standard format number 8 does not exist for the type ''JsonValue''.');
        O.Expect('unused value 8', 'err:InvalidStandardFormat|Standard format number 8 does not exist for the type ''JsonValue''.');
        O.Expect('undefined token 8', 'err:InvalidStandardFormat|Standard format number 8 does not exist for the type ''JsonToken''.');
        O.Expect('token 8', 'err:InvalidStandardFormat|Standard format number 8 does not exist for the type ''JsonToken''.');
        O.Expect('unused token 8', 'err:InvalidStandardFormat|Standard format number 8 does not exist for the type ''JsonToken''.');
        O.Expect('undefined value 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonValue''.');
        O.Expect('value 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonValue''.');
        O.Expect('unused value 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonValue''.');
        O.Expect('undefined token 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonToken''.');
        O.Expect('token 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonToken''.');
        O.Expect('unused token 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonToken''.');
        O.Expect('undefined value 10', 'err:InvalidStandardFormat|Standard format number 10 does not exist for the type ''JsonValue''.');
        O.Expect('value 10', 'err:InvalidStandardFormat|Standard format number 10 does not exist for the type ''JsonValue''.');
        O.Expect('unused value 10', 'err:InvalidStandardFormat|Standard format number 10 does not exist for the type ''JsonValue''.');
        O.Expect('undefined token 10', 'err:InvalidStandardFormat|Standard format number 10 does not exist for the type ''JsonToken''.');
        O.Expect('token 10', 'err:InvalidStandardFormat|Standard format number 10 does not exist for the type ''JsonToken''.');
        O.Expect('unused token 10', 'err:InvalidStandardFormat|Standard format number 10 does not exist for the type ''JsonToken''.');
        O.Expect('undefined value -1', 'err:InvalidStandardFormat|Standard format number -1 does not exist for the type ''JsonValue''.');
        O.Expect('value -1', 'err:InvalidStandardFormat|Standard format number -1 does not exist for the type ''JsonValue''.');
        O.Expect('unused value -1', 'err:InvalidStandardFormat|Standard format number -1 does not exist for the type ''JsonValue''.');
        O.Expect('undefined token -1', 'err:InvalidStandardFormat|Standard format number -1 does not exist for the type ''JsonToken''.');
        O.Expect('token -1', 'err:InvalidStandardFormat|Standard format number -1 does not exist for the type ''JsonToken''.');
        O.Expect('unused token -1', 'err:InvalidStandardFormat|Standard format number -1 does not exist for the type ''JsonToken''.');
        O.Verify();
    end;

    [Test]
    procedure Format_JsonContainer_OtherNumber_Throws()
    // CLAIM: every format number but 0, 1 and 2 raises for a JsonObject and a JsonArray, empty ones too.
    var
        O: Codeunit "Probe Observer";
        J: JsonObject;
        A: JsonArray;
        Std: Integer;
    begin
        Initialize();
        foreach Std in Numbers() do begin
            O.Observe('object ' + Format(Std), ObjText(ObjOf('{"k":[,1]}'), Std));
            O.Observe('unused object ' + Format(Std), ObjText(J, Std));
            O.Observe('array ' + Format(Std), ArrText(ArrOf('[1,,2]'), Std));
            O.Observe('unused array ' + Format(Std), ArrText(A, Std));
        end;
        O.Expect('object 3', 'err:InvalidStandardFormat|Standard format number 3 does not exist for the type ''JsonObject''.');
        O.Expect('unused object 3', 'err:InvalidStandardFormat|Standard format number 3 does not exist for the type ''JsonObject''.');
        O.Expect('array 3', 'err:InvalidStandardFormat|Standard format number 3 does not exist for the type ''JsonArray''.');
        O.Expect('unused array 3', 'err:InvalidStandardFormat|Standard format number 3 does not exist for the type ''JsonArray''.');
        O.Expect('object 4', 'err:InvalidStandardFormat|Standard format number 4 does not exist for the type ''JsonObject''.');
        O.Expect('unused object 4', 'err:InvalidStandardFormat|Standard format number 4 does not exist for the type ''JsonObject''.');
        O.Expect('array 4', 'err:InvalidStandardFormat|Standard format number 4 does not exist for the type ''JsonArray''.');
        O.Expect('unused array 4', 'err:InvalidStandardFormat|Standard format number 4 does not exist for the type ''JsonArray''.');
        O.Expect('object 5', 'err:InvalidStandardFormat|Standard format number 5 does not exist for the type ''JsonObject''.');
        O.Expect('unused object 5', 'err:InvalidStandardFormat|Standard format number 5 does not exist for the type ''JsonObject''.');
        O.Expect('array 5', 'err:InvalidStandardFormat|Standard format number 5 does not exist for the type ''JsonArray''.');
        O.Expect('unused array 5', 'err:InvalidStandardFormat|Standard format number 5 does not exist for the type ''JsonArray''.');
        O.Expect('object 6', 'err:InvalidStandardFormat|Standard format number 6 does not exist for the type ''JsonObject''.');
        O.Expect('unused object 6', 'err:InvalidStandardFormat|Standard format number 6 does not exist for the type ''JsonObject''.');
        O.Expect('array 6', 'err:InvalidStandardFormat|Standard format number 6 does not exist for the type ''JsonArray''.');
        O.Expect('unused array 6', 'err:InvalidStandardFormat|Standard format number 6 does not exist for the type ''JsonArray''.');
        O.Expect('object 7', 'err:InvalidStandardFormat|Standard format number 7 does not exist for the type ''JsonObject''.');
        O.Expect('unused object 7', 'err:InvalidStandardFormat|Standard format number 7 does not exist for the type ''JsonObject''.');
        O.Expect('array 7', 'err:InvalidStandardFormat|Standard format number 7 does not exist for the type ''JsonArray''.');
        O.Expect('unused array 7', 'err:InvalidStandardFormat|Standard format number 7 does not exist for the type ''JsonArray''.');
        O.Expect('object 8', 'err:InvalidStandardFormat|Standard format number 8 does not exist for the type ''JsonObject''.');
        O.Expect('unused object 8', 'err:InvalidStandardFormat|Standard format number 8 does not exist for the type ''JsonObject''.');
        O.Expect('array 8', 'err:InvalidStandardFormat|Standard format number 8 does not exist for the type ''JsonArray''.');
        O.Expect('unused array 8', 'err:InvalidStandardFormat|Standard format number 8 does not exist for the type ''JsonArray''.');
        O.Expect('object 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonObject''.');
        O.Expect('unused object 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonObject''.');
        O.Expect('array 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonArray''.');
        O.Expect('unused array 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonArray''.');
        O.Expect('object 10', 'err:InvalidStandardFormat|Standard format number 10 does not exist for the type ''JsonObject''.');
        O.Expect('unused object 10', 'err:InvalidStandardFormat|Standard format number 10 does not exist for the type ''JsonObject''.');
        O.Expect('array 10', 'err:InvalidStandardFormat|Standard format number 10 does not exist for the type ''JsonArray''.');
        O.Expect('unused array 10', 'err:InvalidStandardFormat|Standard format number 10 does not exist for the type ''JsonArray''.');
        O.Expect('object -1', 'err:InvalidStandardFormat|Standard format number -1 does not exist for the type ''JsonObject''.');
        O.Expect('unused object -1', 'err:InvalidStandardFormat|Standard format number -1 does not exist for the type ''JsonObject''.');
        O.Expect('array -1', 'err:InvalidStandardFormat|Standard format number -1 does not exist for the type ''JsonArray''.');
        O.Expect('unused array -1', 'err:InvalidStandardFormat|Standard format number -1 does not exist for the type ''JsonArray''.');
        O.Verify();
    end;

    [Test]
    procedure Format_VariantOfUndefinedJson_EveryNumber()
    // CLAIM: a Variant that holds a Json value formats alike; the error of a number other than 9 names Variant.
    var
        O: Codeunit "Probe Observer";
        Std: Integer;
    begin
        Initialize();
        foreach Std in Numbers() do begin
            O.Observe('value ' + Format(Std), VariantText(Undefined(), Std));
            O.Observe('object ' + Format(Std), VariantText(ObjOf('{"k":[,1]}'), Std));
        end;
        for Std := 0 to 2 do begin
            O.Observe('value ' + Format(Std), VariantText(Undefined(), Std));
            O.Observe('token ' + Format(Std), VariantText(TokOf('undefined'), Std));
            O.Observe('object ' + Format(Std), VariantText(ObjOf('{"k":[,1]}'), Std));
            O.Observe('array ' + Format(Std), VariantText(ArrOf('[1,,2]'), Std));
        end;
        O.Expect('value 3', 'err:InvalidStandardFormat|Standard format number 3 does not exist for the type ''Variant''.');
        O.Expect('object 3', 'err:InvalidStandardFormat|Standard format number 3 does not exist for the type ''Variant''.');
        O.Expect('value 4', 'err:InvalidStandardFormat|Standard format number 4 does not exist for the type ''Variant''.');
        O.Expect('object 4', 'err:InvalidStandardFormat|Standard format number 4 does not exist for the type ''Variant''.');
        O.Expect('value 5', 'err:InvalidStandardFormat|Standard format number 5 does not exist for the type ''Variant''.');
        O.Expect('object 5', 'err:InvalidStandardFormat|Standard format number 5 does not exist for the type ''Variant''.');
        O.Expect('value 6', 'err:InvalidStandardFormat|Standard format number 6 does not exist for the type ''Variant''.');
        O.Expect('object 6', 'err:InvalidStandardFormat|Standard format number 6 does not exist for the type ''Variant''.');
        O.Expect('value 7', 'err:InvalidStandardFormat|Standard format number 7 does not exist for the type ''Variant''.');
        O.Expect('object 7', 'err:InvalidStandardFormat|Standard format number 7 does not exist for the type ''Variant''.');
        O.Expect('value 8', 'err:InvalidStandardFormat|Standard format number 8 does not exist for the type ''Variant''.');
        O.Expect('object 8', 'err:InvalidStandardFormat|Standard format number 8 does not exist for the type ''Variant''.');
        O.Expect('value 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonValue''.');
        O.Expect('object 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonObject''.');
        O.Expect('value 10', 'err:InvalidStandardFormat|Standard format number 10 does not exist for the type ''Variant''.');
        O.Expect('object 10', 'err:InvalidStandardFormat|Standard format number 10 does not exist for the type ''Variant''.');
        O.Expect('value -1', 'err:InvalidStandardFormat|Standard format number -1 does not exist for the type ''Variant''.');
        O.Expect('object -1', 'err:InvalidStandardFormat|Standard format number -1 does not exist for the type ''Variant''.');
        O.Expect('value 0', 'undefined');
        O.Expect('token 0', 'undefined');
        O.Expect('object 0', '{"k":[undefined,1]}');
        O.Expect('array 0', '[1,undefined,2]');
        O.Expect('value 1', 'undefined');
        O.Expect('token 1', 'undefined');
        O.Expect('object 1', '{"k":[undefined,1]}');
        O.Expect('array 1', '[1,undefined,2]');
        O.Expect('value 2', 'undefined');
        O.Expect('token 2', 'undefined');
        O.Expect('object 2', '{"k":[undefined,1]}');
        O.Expect('array 2', '[1,undefined,2]');
        O.Verify();
    end;

    [Test]
    procedure Format_JsonTypes_Length_CutsAndPadsOnTheRight()
    // CLAIM: a length cuts the text to it and a positive one pads the text on the right.
    var
        O: Codeunit "Probe Observer";
        Undef: Variant;
        Obj: Variant;
    begin
        Initialize();
        Undef := Undefined();
        Obj := ObjOf('{"k":[,1]}');
        O.Observe('undefined value', '[' + Format(Undefined(), 1) + ']' + '[' + Format(Undefined(), 3) + ']' + '[' + Format(Undefined(), -1) + ']' + '[' + Format(Undefined(), -3) + ']' + '[' + Format(Undefined(), 40) + ']' + '[' + Format(Undefined(), -40) + ']' + '[' + Format(Undefined(), 40, 1) + '][' + Format(Undefined(), -3, 2) + ']');
        O.Observe('value', '[' + Format(TokOf('"x"').AsValue(), 1) + ']' + '[' + Format(TokOf('"x"').AsValue(), 3) + ']' + '[' + Format(TokOf('"x"').AsValue(), -1) + ']' + '[' + Format(TokOf('"x"').AsValue(), -3) + ']' + '[' + Format(TokOf('"x"').AsValue(), 40) + ']' + '[' + Format(TokOf('"x"').AsValue(), -40) + ']' + '[' + Format(TokOf('"x"').AsValue(), 40, 1) + '][' + Format(TokOf('"x"').AsValue(), -3, 2) + ']');
        O.Observe('undefined token', '[' + Format(TokOf('undefined'), 1) + ']' + '[' + Format(TokOf('undefined'), 3) + ']' + '[' + Format(TokOf('undefined'), -1) + ']' + '[' + Format(TokOf('undefined'), -3) + ']' + '[' + Format(TokOf('undefined'), 40) + ']' + '[' + Format(TokOf('undefined'), -40) + ']' + '[' + Format(TokOf('undefined'), 40, 1) + '][' + Format(TokOf('undefined'), -3, 2) + ']');
        O.Observe('token', '[' + Format(TokOf('12.5'), 1) + ']' + '[' + Format(TokOf('12.5'), 3) + ']' + '[' + Format(TokOf('12.5'), -1) + ']' + '[' + Format(TokOf('12.5'), -3) + ']' + '[' + Format(TokOf('12.5'), 40) + ']' + '[' + Format(TokOf('12.5'), -40) + ']' + '[' + Format(TokOf('12.5'), 40, 1) + '][' + Format(TokOf('12.5'), -3, 2) + ']');
        O.Observe('object', '[' + Format(ObjOf('{"k":[,1]}'), 1) + ']' + '[' + Format(ObjOf('{"k":[,1]}'), 3) + ']' + '[' + Format(ObjOf('{"k":[,1]}'), -1) + ']' + '[' + Format(ObjOf('{"k":[,1]}'), -3) + ']' + '[' + Format(ObjOf('{"k":[,1]}'), 40) + ']' + '[' + Format(ObjOf('{"k":[,1]}'), -40) + ']' + '[' + Format(ObjOf('{"k":[,1]}'), 40, 1) + '][' + Format(ObjOf('{"k":[,1]}'), -3, 2) + ']');
        O.Observe('array', '[' + Format(ArrOf('[1,,2]'), 1) + ']' + '[' + Format(ArrOf('[1,,2]'), 3) + ']' + '[' + Format(ArrOf('[1,,2]'), -1) + ']' + '[' + Format(ArrOf('[1,,2]'), -3) + ']' + '[' + Format(ArrOf('[1,,2]'), 40) + ']' + '[' + Format(ArrOf('[1,,2]'), -40) + ']' + '[' + Format(ArrOf('[1,,2]'), 40, 1) + '][' + Format(ArrOf('[1,,2]'), -3, 2) + ']');
        O.Observe('undefined value in a variant', '[' + Format(Undef, 1) + '][' + Format(Undef, 3) + '][' + Format(Undef, -1) + '][' + Format(Undef, -3) + '][' + Format(Undef, 40) + '][' + Format(Undef, -40) + '][' + Format(Undef, 40, 1) + '][' + Format(Undef, -3, 2) + ']');
        O.Observe('object in a variant', '[' + Format(Obj, 1) + '][' + Format(Obj, 3) + '][' + Format(Obj, -1) + '][' + Format(Obj, -3) + '][' + Format(Obj, 40) + '][' + Format(Obj, -40) + '][' + Format(Obj, 40, 1) + '][' + Format(Obj, -3, 2) + ']');
        asserterror Error(Format(Undefined(), 40, 9));
        O.Observe('undefined value 40 9', ErrorShown());
        asserterror Error(Format(ArrOf('[1]'), -1, 3));
        O.Observe('array -1 3', ErrorShown());
        O.Expect('undefined value', '[u][und][u][und][undefined                               ][undefined][undefined                               ][und]');
        O.Expect('value', '["]["x"]["]["x"]["x"                                     ]["x"]["x"                                     ]["x"]');
        O.Expect('undefined token', '[u][und][u][und][undefined                               ][undefined][undefined                               ][und]');
        O.Expect('token', '[1][12.][1][12.][12.5                                    ][12.5][12.5                                    ][12.]');
        O.Expect('object', '[{][{"k][{][{"k][{"k":[undefined,1]}                     ][{"k":[undefined,1]}][{"k":[undefined,1]}                     ][{"k]');
        O.Expect('array', '[[][[1,][[][[1,][[1,undefined,2]                         ][[1,undefined,2]][[1,undefined,2]                         ][[1,]');
        O.Expect('undefined value in a variant', '[u][und][u][und][undefined                               ][undefined][undefined                               ][und]');
        O.Expect('object in a variant', '[{][{"k][{][{"k][{"k":[undefined,1]}                     ][{"k":[undefined,1]}][{"k":[undefined,1]}                     ][{"k]');
        O.Expect('undefined value 40 9', 'err:InvalidStandardFormat|Standard format number 9 does not exist for the type ''JsonValue''.');
        O.Expect('array -1 3', 'err:InvalidStandardFormat|Standard format number 3 does not exist for the type ''JsonArray''.');
        O.Verify();
    end;

    local procedure Strings() Result: List of [Text]
    begin
        Result.Add('');
        Result.Add('<Text>');
        Result.Add('<Standard Format,0>');
        Result.Add('<Standard Format,1>');
        Result.Add('<Standard Format,2>');
        Result.Add('<Standard Format,3>');
        Result.Add('<Standard Format,9>');
        Result.Add('<Integer>');
        Result.Add('<Precision,2:2><Standard Format,0>');
        Result.Add('abc');
        Result.Add('<Foo>');
        Result.Add('<');
    end;

    [Test]
    procedure Format_JsonTypes_FormatString_IsNotRead()
    // CLAIM: a format string, valid or not, changes nothing, and with one the length is not used either.
    var
        O: Codeunit "Probe Observer";
        Fmt: Text;
        Undef: Variant;
        Obj: Variant;
    begin
        Initialize();
        Undef := Undefined();
        Obj := ObjOf('{"k":[,1]}');
        foreach Fmt in Strings() do begin
            O.Observe('undefined value ' + Fmt, '[' + Format(Undefined(), 0, Fmt) + '][' + Format(Undefined(), 3, Fmt) + '][' + Format(Undefined(), 40, Fmt) + '][' + Format(Undefined(), -3, Fmt) + ']');
            O.Observe('value ' + Fmt, '[' + Format(TokOf('"x"').AsValue(), 0, Fmt) + '][' + Format(TokOf('"x"').AsValue(), 3, Fmt) + '][' + Format(TokOf('"x"').AsValue(), 40, Fmt) + '][' + Format(TokOf('"x"').AsValue(), -3, Fmt) + ']');
            O.Observe('undefined token ' + Fmt, '[' + Format(TokOf('undefined'), 0, Fmt) + '][' + Format(TokOf('undefined'), 3, Fmt) + '][' + Format(TokOf('undefined'), 40, Fmt) + '][' + Format(TokOf('undefined'), -3, Fmt) + ']');
            O.Observe('token ' + Fmt, '[' + Format(TokOf('12.5'), 0, Fmt) + '][' + Format(TokOf('12.5'), 3, Fmt) + '][' + Format(TokOf('12.5'), 40, Fmt) + '][' + Format(TokOf('12.5'), -3, Fmt) + ']');
            O.Observe('object ' + Fmt, '[' + Format(ObjOf('{"k":[,1]}'), 0, Fmt) + '][' + Format(ObjOf('{"k":[,1]}'), 3, Fmt) + '][' + Format(ObjOf('{"k":[,1]}'), 40, Fmt) + '][' + Format(ObjOf('{"k":[,1]}'), -3, Fmt) + ']');
            O.Observe('array ' + Fmt, '[' + Format(ArrOf('[1,,2]'), 0, Fmt) + '][' + Format(ArrOf('[1,,2]'), 3, Fmt) + '][' + Format(ArrOf('[1,,2]'), 40, Fmt) + '][' + Format(ArrOf('[1,,2]'), -3, Fmt) + ']');
            O.Observe('undefined value in a variant ' + Fmt, '[' + Format(Undef, 0, Fmt) + '][' + Format(Undef, 3, Fmt) + '][' + Format(Undef, 40, Fmt) + '][' + Format(Undef, -3, Fmt) + ']');
            O.Observe('object in a variant ' + Fmt, '[' + Format(Obj, 0, Fmt) + '][' + Format(Obj, 3, Fmt) + '][' + Format(Obj, 40, Fmt) + '][' + Format(Obj, -3, Fmt) + ']');
        end;
        O.Expect('undefined value ', '[undefined][undefined][undefined][undefined]');
        O.Expect('value ', '["x"]["x"]["x"]["x"]');
        O.Expect('undefined token ', '[undefined][undefined][undefined][undefined]');
        O.Expect('token ', '[12.5][12.5][12.5][12.5]');
        O.Expect('object ', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('array ', '[[1,undefined,2]][[1,undefined,2]][[1,undefined,2]][[1,undefined,2]]');
        O.Expect('undefined value in a variant ', '[undefined][undefined][undefined][undefined]');
        O.Expect('object in a variant ', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('undefined value <Text>', '[undefined][undefined][undefined][undefined]');
        O.Expect('value <Text>', '["x"]["x"]["x"]["x"]');
        O.Expect('undefined token <Text>', '[undefined][undefined][undefined][undefined]');
        O.Expect('token <Text>', '[12.5][12.5][12.5][12.5]');
        O.Expect('object <Text>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('array <Text>', '[[1,undefined,2]][[1,undefined,2]][[1,undefined,2]][[1,undefined,2]]');
        O.Expect('undefined value in a variant <Text>', '[undefined][undefined][undefined][undefined]');
        O.Expect('object in a variant <Text>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('undefined value <Standard Format,0>', '[undefined][undefined][undefined][undefined]');
        O.Expect('value <Standard Format,0>', '["x"]["x"]["x"]["x"]');
        O.Expect('undefined token <Standard Format,0>', '[undefined][undefined][undefined][undefined]');
        O.Expect('token <Standard Format,0>', '[12.5][12.5][12.5][12.5]');
        O.Expect('object <Standard Format,0>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('array <Standard Format,0>', '[[1,undefined,2]][[1,undefined,2]][[1,undefined,2]][[1,undefined,2]]');
        O.Expect('undefined value in a variant <Standard Format,0>', '[undefined][undefined][undefined][undefined]');
        O.Expect('object in a variant <Standard Format,0>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('undefined value <Standard Format,1>', '[undefined][undefined][undefined][undefined]');
        O.Expect('value <Standard Format,1>', '["x"]["x"]["x"]["x"]');
        O.Expect('undefined token <Standard Format,1>', '[undefined][undefined][undefined][undefined]');
        O.Expect('token <Standard Format,1>', '[12.5][12.5][12.5][12.5]');
        O.Expect('object <Standard Format,1>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('array <Standard Format,1>', '[[1,undefined,2]][[1,undefined,2]][[1,undefined,2]][[1,undefined,2]]');
        O.Expect('undefined value in a variant <Standard Format,1>', '[undefined][undefined][undefined][undefined]');
        O.Expect('object in a variant <Standard Format,1>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('undefined value <Standard Format,2>', '[undefined][undefined][undefined][undefined]');
        O.Expect('value <Standard Format,2>', '["x"]["x"]["x"]["x"]');
        O.Expect('undefined token <Standard Format,2>', '[undefined][undefined][undefined][undefined]');
        O.Expect('token <Standard Format,2>', '[12.5][12.5][12.5][12.5]');
        O.Expect('object <Standard Format,2>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('array <Standard Format,2>', '[[1,undefined,2]][[1,undefined,2]][[1,undefined,2]][[1,undefined,2]]');
        O.Expect('undefined value in a variant <Standard Format,2>', '[undefined][undefined][undefined][undefined]');
        O.Expect('object in a variant <Standard Format,2>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('undefined value <Standard Format,3>', '[undefined][undefined][undefined][undefined]');
        O.Expect('value <Standard Format,3>', '["x"]["x"]["x"]["x"]');
        O.Expect('undefined token <Standard Format,3>', '[undefined][undefined][undefined][undefined]');
        O.Expect('token <Standard Format,3>', '[12.5][12.5][12.5][12.5]');
        O.Expect('object <Standard Format,3>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('array <Standard Format,3>', '[[1,undefined,2]][[1,undefined,2]][[1,undefined,2]][[1,undefined,2]]');
        O.Expect('undefined value in a variant <Standard Format,3>', '[undefined][undefined][undefined][undefined]');
        O.Expect('object in a variant <Standard Format,3>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('undefined value <Standard Format,9>', '[undefined][undefined][undefined][undefined]');
        O.Expect('value <Standard Format,9>', '["x"]["x"]["x"]["x"]');
        O.Expect('undefined token <Standard Format,9>', '[undefined][undefined][undefined][undefined]');
        O.Expect('token <Standard Format,9>', '[12.5][12.5][12.5][12.5]');
        O.Expect('object <Standard Format,9>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('array <Standard Format,9>', '[[1,undefined,2]][[1,undefined,2]][[1,undefined,2]][[1,undefined,2]]');
        O.Expect('undefined value in a variant <Standard Format,9>', '[undefined][undefined][undefined][undefined]');
        O.Expect('object in a variant <Standard Format,9>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('undefined value <Integer>', '[undefined][undefined][undefined][undefined]');
        O.Expect('value <Integer>', '["x"]["x"]["x"]["x"]');
        O.Expect('undefined token <Integer>', '[undefined][undefined][undefined][undefined]');
        O.Expect('token <Integer>', '[12.5][12.5][12.5][12.5]');
        O.Expect('object <Integer>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('array <Integer>', '[[1,undefined,2]][[1,undefined,2]][[1,undefined,2]][[1,undefined,2]]');
        O.Expect('undefined value in a variant <Integer>', '[undefined][undefined][undefined][undefined]');
        O.Expect('object in a variant <Integer>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('undefined value <Precision,2:2><Standard Format,0>', '[undefined][undefined][undefined][undefined]');
        O.Expect('value <Precision,2:2><Standard Format,0>', '["x"]["x"]["x"]["x"]');
        O.Expect('undefined token <Precision,2:2><Standard Format,0>', '[undefined][undefined][undefined][undefined]');
        O.Expect('token <Precision,2:2><Standard Format,0>', '[12.5][12.5][12.5][12.5]');
        O.Expect('object <Precision,2:2><Standard Format,0>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('array <Precision,2:2><Standard Format,0>', '[[1,undefined,2]][[1,undefined,2]][[1,undefined,2]][[1,undefined,2]]');
        O.Expect('undefined value in a variant <Precision,2:2><Standard Format,0>', '[undefined][undefined][undefined][undefined]');
        O.Expect('object in a variant <Precision,2:2><Standard Format,0>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('undefined value abc', '[undefined][undefined][undefined][undefined]');
        O.Expect('value abc', '["x"]["x"]["x"]["x"]');
        O.Expect('undefined token abc', '[undefined][undefined][undefined][undefined]');
        O.Expect('token abc', '[12.5][12.5][12.5][12.5]');
        O.Expect('object abc', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('array abc', '[[1,undefined,2]][[1,undefined,2]][[1,undefined,2]][[1,undefined,2]]');
        O.Expect('undefined value in a variant abc', '[undefined][undefined][undefined][undefined]');
        O.Expect('object in a variant abc', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('undefined value <Foo>', '[undefined][undefined][undefined][undefined]');
        O.Expect('value <Foo>', '["x"]["x"]["x"]["x"]');
        O.Expect('undefined token <Foo>', '[undefined][undefined][undefined][undefined]');
        O.Expect('token <Foo>', '[12.5][12.5][12.5][12.5]');
        O.Expect('object <Foo>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('array <Foo>', '[[1,undefined,2]][[1,undefined,2]][[1,undefined,2]][[1,undefined,2]]');
        O.Expect('undefined value in a variant <Foo>', '[undefined][undefined][undefined][undefined]');
        O.Expect('object in a variant <Foo>', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('undefined value <', '[undefined][undefined][undefined][undefined]');
        O.Expect('value <', '["x"]["x"]["x"]["x"]');
        O.Expect('undefined token <', '[undefined][undefined][undefined][undefined]');
        O.Expect('token <', '[12.5][12.5][12.5][12.5]');
        O.Expect('object <', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Expect('array <', '[[1,undefined,2]][[1,undefined,2]][[1,undefined,2]][[1,undefined,2]]');
        O.Expect('undefined value in a variant <', '[undefined][undefined][undefined][undefined]');
        O.Expect('object in a variant <', '[{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}][{"k":[undefined,1]}]');
        O.Verify();
    end;

    [Test]
    procedure Format_JsonTypes_GermanGlobalLanguage_TranslatesOnlyTheError()
    // CLAIM: the text does not follow GlobalLanguage, the error of a missing number does.
    var
        O: Codeunit "Probe Observer";
        Shown: Text;
        Std: Integer;
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        Shown := Format(Undefined()) + ' ' + Format(TokOf('1234.5')) + ' ' + Format(ArrOf('[true,,1.5]'), 0, 1);
        for Std := 3 to 9 do
            if Std in [3, 9] then
                Shown += ' ' + ValText(Undefined(), Std) + ' ' + TokText(TokOf('undefined'), Std) + ' ' + ObjText(ObjOf('{}'), Std) + ' ' + ArrText(ArrOf('[1]'), Std);
        GlobalLanguage(Before);
        O.Observe('german', Shown);
        O.Expect('german', 'undefined 1234.5 [true,undefined,1.5] err:InvalidStandardFormat|Die Standardformatnummer 3 ist für den Typ ''JsonValue'' nicht vorhanden. err:InvalidStandardFormat|Die Standardformatnummer 3 ist für den Typ ''JsonToken'' nicht vorhanden. err:InvalidStandardFormat|Die Standardformatnummer 3 ist für den Typ ''JsonObject'' nicht vorhanden. err:InvalidStandardFormat|Die Standardformatnummer 3 ist für den Typ ''JsonArray'' nicht vorhanden. err:InvalidStandardFormat|Die Standardformatnummer 9 ist für den Typ ''JsonValue'' nicht vorhanden. err:InvalidStandardFormat|Die Standardformatnummer 9 ist für den Typ ''JsonToken'' nicht vorhanden. err:InvalidStandardFormat|Die Standardformatnummer 9 ist für den Typ ''JsonObject'' nicht vorhanden. err:InvalidStandardFormat|Die Standardformatnummer 9 ist für den Typ ''JsonArray'' nicht vorhanden.');
        O.Verify();
    end;

    [Test]
    procedure Format_UndefinedJson_InStrSubstNoAndError()
    // CLAIM: StrSubstNo and Error show the text of Format.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        O.Observe('StrSubstNo', StrSubstNo('%1|%2|%3|%4', Undefined(), TokOf('undefined'), ObjOf('{"k":[,1]}'), ArrOf('[1,,2]')));
        asserterror Error('%1|%2', Undefined(), ArrOf('[Infinity]'));
        O.Observe('Error', GetLastErrorText());
        O.Expect('StrSubstNo', 'undefined|undefined|{"k":[undefined,1]}|[1,undefined,2]');
        O.Expect('Error', 'undefined|["Infinity"]');
        O.Verify();
    end;
}
