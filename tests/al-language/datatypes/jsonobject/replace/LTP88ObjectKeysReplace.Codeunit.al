// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonobject/jsonobject-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 74408
// Probe: written against BC 29 (runtime 16); P88; the values are measured later on a local BC 29 service tier.
// Facts: JsonObject Add existing key, Replace missing key, Remove, Keys, key edge cases
// BC versions: 29

codeunit 56373 "LT P88 Object Keys Replace"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Txt(O: JsonObject): Text
    var
        R: Text;
    begin
        O.WriteTo(R);
        exit(R);
    end;

    [Test]
    procedure Replace_ExistingAndMissing()
    var
        O: JsonObject;
    begin
        O.Add('a', 1);
        O.Add('b', 2);
        O.Add('c', 3);
        O.Replace('b', 'two');
        Observer.Observe('replace_b', Txt(O));
        O.Replace('c', 3.5);
        Observer.Observe('replace_c', Txt(O));
        O.Replace('a', true);
        Observer.Observe('replace_a', Txt(O));
        asserterror O.Replace('zzz', 1);
        Observer.ObserveError('replace_missing');
        asserterror O.Replace('B', 1);
        Observer.ObserveError('replace_other_case');
        asserterror O.Replace('', 1);
        Observer.ObserveError('replace_empty_key');
        Observer.Observe('after_errors', Txt(O));
        Observer.Observe('count', Format(O.Keys().Count()));
        Observer.Expect('replace_b', '{"a":1,"c":3,"b":"two"}');
        Observer.Expect('replace_c', '{"a":1,"b":"two","c":3.5}');
        Observer.Expect('replace_a', '{"b":"two","c":3.5,"a":true}');
        Observer.Expect('replace_missing|text', 'There is no property with the ''zzz'' key on the JSON object.');
        Observer.Expect('replace_missing|code', 'JsonPropertyNotFound');
        Observer.Expect('replace_other_case|text', 'There is no property with the ''B'' key on the JSON object.');
        Observer.Expect('replace_other_case|code', 'JsonPropertyNotFound');
        Observer.Expect('replace_empty_key|text', 'There is no property with the '''' key on the JSON object.');
        Observer.Expect('replace_empty_key|code', 'JsonPropertyNotFound');
        Observer.Expect('after_errors', '{"b":"two","c":3.5,"a":true}');
        Observer.Expect('count', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Replace_EmptyObject()
    var
        O: JsonObject;
    begin
        asserterror O.Replace('a', 1);
        Observer.ObserveError('replace_in_empty');
        Observer.Observe('text', Txt(O));
        Observer.Expect('replace_in_empty|text', 'There is no property with the ''a'' key on the JSON object.');
        Observer.Expect('replace_in_empty|code', 'JsonPropertyNotFound');
        Observer.Expect('text', '{}');
        Observer.Verify();
    end;

    [Test]
    procedure Replace_ContainerOrder()
    var
        O: JsonObject;
        Jo: JsonObject;
        Ja: JsonArray;
    begin
        O.ReadFrom('{"first":1,"second":2,"third":3}');
        Jo.Add('n', 1);
        Ja.Add('x');
        O.Replace('second', Jo);
        Observer.Observe('replace_with_object', Txt(O));
        O.Replace('first', Ja);
        Observer.Observe('replace_with_array', Txt(O));
        Observer.Expect('replace_with_object', '{"first":1,"third":3,"second":{"n":1}}');
        Observer.Expect('replace_with_array', '{"third":3,"second":{"n":1},"first":["x"]}');
        Observer.Verify();
    end;
}
