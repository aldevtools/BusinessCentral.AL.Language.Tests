// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonvalue/jsonvalue-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 72504
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 72504 "LT JsT Value Setters"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure NullAndUndefined()
    var
        V: JsonValue;
        Txt: Text;
    begin
        Observer.Observe('default_isnull', Format(V.IsNull()));
        Observer.Observe('default_isundefined', Format(V.IsUndefined()));
        V.SetValueToNull();
        Observer.Observe('null_isnull', Format(V.IsNull()));
        Observer.Observe('null_isundefined', Format(V.IsUndefined()));
        V.WriteTo(Txt);
        Observer.Observe('null_text', Txt);
        V.SetValueToUndefined();
        Observer.Observe('undef_isnull', Format(V.IsNull()));
        Observer.Observe('undef_isundefined', Format(V.IsUndefined()));
        V.WriteTo(Txt);
        Observer.Observe('undef_text', Txt);
        V.SetValue(1);
        Observer.Observe('int_isnull', Format(V.IsNull()));
        Observer.Observe('int_isundefined', Format(V.IsUndefined()));
        V.SetValueToNull();
        Observer.Observe('null_again', Format(V.IsNull()));
        Observer.Expect('default_isnull', 'Yes');
        Observer.Expect('default_isundefined', 'No');
        Observer.Expect('null_isnull', 'Yes');
        Observer.Expect('null_isundefined', 'No');
        Observer.Expect('null_text', 'null');
        Observer.Expect('undef_isnull', 'No');
        Observer.Expect('undef_isundefined', 'Yes');
        Observer.Expect('undef_text', 'undefined');
        Observer.Expect('int_isnull', 'No');
        Observer.Expect('int_isundefined', 'No');
        Observer.Expect('null_again', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure UndefinedInContainers()
    var
        V: JsonValue;
        O: JsonObject;
        A: JsonArray;
        Txt: Text;
    begin
        V.SetValueToUndefined();
        O.Add('u', V);
        O.WriteTo(Txt);
        Observer.Observe('object_text', Txt);
        Observer.Observe('object_count', Format(O.Keys().Count()));
        A.Add(V);
        A.WriteTo(Txt);
        Observer.Observe('array_text', Txt);
        Observer.Observe('array_count', Format(A.Count()));
        V.SetValueToNull();
        A.Add(V);
        A.WriteTo(Txt);
        Observer.Observe('array_with_null', Txt);
        Observer.Expect('object_text', '{"u":undefined}');
        Observer.Expect('object_count', '1');
        Observer.Expect('array_text', '[undefined]');
        Observer.Expect('array_count', '1');
        Observer.Expect('array_with_null', '[undefined,null]');
        Observer.Verify();
    end;

    [Test]
    procedure ValueInContainerReference()
    var
        V: JsonValue;
        A: JsonArray;
        T: JsonToken;
        Txt: Text;
    begin
        V.SetValue(1);
        A.Add(V);
        V.SetValue(2);
        A.WriteTo(Txt);
        Observer.Observe('array_after_setvalue', Txt);
        A.Get(0, T);
        T.AsValue().SetValue(3);
        A.WriteTo(Txt);
        Observer.Observe('array_after_token_setvalue', Txt);
        Observer.Observe('var_value', V.AsText());
        Observer.Expect('array_after_setvalue', '[1]');
        Observer.Expect('array_after_token_setvalue', '[1]');
        Observer.Expect('var_value', '2');
        Observer.Verify();
    end;
}
