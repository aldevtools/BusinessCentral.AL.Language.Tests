// Observe-only probes (writer A). Rows: JSON WriteTo compact, ReadFrom wrong kind, Add copy/share, Path, ISO reads,
// typed getter errors, exponent floats, Duration/Time/DateTime values, YAML.
codeunit 56360 "PA Json Contracts ReadFrom"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReadFrom_ArrayIntoObject_ResultUsed()
    var
        O: Codeunit "Probe Observer";
        Obj: JsonObject;
        Arr: JsonArray;
    begin
        O.Observe('array_into_object', Format(Obj.ReadFrom('[1,2]')));
        O.Observe('object_into_array', Format(Arr.ReadFrom('{"a":1}')));
        O.Observe('scalar_into_object', Format(Obj.ReadFrom('5')));
        O.Observe('empty_into_object', Format(Obj.ReadFrom('')));
        O.Observe('null_into_object', Format(Obj.ReadFrom('null')));
        O.Observe('invalid_into_object', Format(Obj.ReadFrom('{bad')));
        O.Expect('array_into_object', 'No');
        O.Expect('object_into_array', 'No');
        O.Expect('scalar_into_object', 'No');
        O.Expect('empty_into_object', 'No');
        O.Expect('null_into_object', 'No');
        O.Expect('invalid_into_object', 'No');
        O.Verify();
    end;

    [Test]
    procedure ReadFrom_ArrayIntoObject_Statement()
    var
        O: Codeunit "Probe Observer";
        Obj: JsonObject;
    begin
        asserterror Obj.ReadFrom('[1,2]');
        O.ObserveError('array_into_object_statement');
        O.Expect('array_into_object_statement|text', 'JSON tokens of type ''Array'' are not supported by this implementation.');
        O.Expect('array_into_object_statement|code', 'InvalidJsonType');
        O.Verify();
    end;

    [Test]
    procedure ReadFrom_ObjectIntoArray_Statement()
    var
        O: Codeunit "Probe Observer";
        Arr: JsonArray;
    begin
        asserterror Arr.ReadFrom('{"a":1}');
        O.ObserveError('object_into_array_statement');
        O.Expect('object_into_array_statement|text', 'JSON tokens of type ''Object'' are not supported by this implementation.');
        O.Expect('object_into_array_statement|code', 'InvalidJsonType');
        O.Verify();
    end;

    [Test]
    procedure ReadFrom_Invalid_Statement()
    var
        O: Codeunit "Probe Observer";
        Obj: JsonObject;
        Tok: JsonToken;
    begin
        asserterror Obj.ReadFrom('{bad');
        O.ObserveError('invalid_object');
        asserterror Tok.ReadFrom('');
        O.ObserveError('empty_token');
        Tok.ReadFrom('{"a":1} trailing');
        O.Observe('trailing_garbage', 'no error');
        O.Expect('invalid_object|text', 'The data does not represent a valid JSON token.');
        O.Expect('invalid_object|code', 'InvalidJsonData');
        O.Expect('empty_token|text', 'The data does not represent a valid JSON token.');
        O.Expect('empty_token|code', 'InvalidJsonData');
        O.Expect('trailing_garbage', 'no error');
        O.Verify();
    end;
}
