// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-format-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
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
}
