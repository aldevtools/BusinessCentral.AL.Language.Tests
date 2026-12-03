// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonarray/jsonarray-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 74406
// Probe: written against BC 29 (runtime 16); P88; the values are measured later on a local BC 29 service tier.
// Facts: JsonArray index errors, RemoveAt, IndexOf per value type
// BC versions: 29

codeunit 56371 "LT P88 Array Index IndexOf"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Mixed(var A: JsonArray)
    var
        Bi: BigInteger;
    begin
        Clear(A);
        Bi := 2147483647;
        Bi := Bi * 3;
        A.Add(true);
        A.Add(42);
        A.Add('hello');
        A.Add(12.345);
        A.Add(DMY2Date(15, 3, 2024));
        A.Add(143015T);
        A.Add(CreateDateTime(DMY2Date(15, 3, 2024), 143015T));
        A.Add(Bi);
        A.Add(90061001);
    end;

    local procedure Tok(var V: JsonValue): JsonToken
    begin
        exit(V.AsToken());
    end;

    [Test]
    procedure IndexOf_ByValueType()
    var
        A: JsonArray;
        V: JsonValue;
        Bi: BigInteger;
        Op: Option Alpha,Beta,Gamma;
    begin
        Mixed(A);
        Bi := 2147483647;
        Bi := Bi * 3;
        V.SetValue(true);
        Observer.Observe('indexof_true', Format(A.IndexOf(Tok(V))));
        V.SetValue(false);
        Observer.Observe('indexof_false', Format(A.IndexOf(Tok(V))));
        V.SetValue(42);
        Observer.Observe('indexof_42', Format(A.IndexOf(Tok(V))));
        V.SetValue(43);
        Observer.Observe('indexof_43', Format(A.IndexOf(Tok(V))));
        V.SetValue('hello');
        Observer.Observe('indexof_hello', Format(A.IndexOf(Tok(V))));
        V.SetValue('HELLO');
        Observer.Observe('indexof_HELLO', Format(A.IndexOf(Tok(V))));
        V.SetValue(12.345);
        Observer.Observe('indexof_12_345', Format(A.IndexOf(Tok(V))));
        V.SetValue(12.3450);
        Observer.Observe('indexof_12_3450', Format(A.IndexOf(Tok(V))));
        V.SetValue(DMY2Date(15, 3, 2024));
        Observer.Observe('indexof_date', Format(A.IndexOf(Tok(V))));
        V.SetValue(DMY2Date(16, 3, 2024));
        Observer.Observe('indexof_date_other', Format(A.IndexOf(Tok(V))));
        V.SetValue(143015T);
        Observer.Observe('indexof_time', Format(A.IndexOf(Tok(V))));
        V.SetValue(CreateDateTime(DMY2Date(15, 3, 2024), 143015T));
        Observer.Observe('indexof_datetime', Format(A.IndexOf(Tok(V))));
        V.SetValue(Bi);
        Observer.Observe('indexof_bigint', Format(A.IndexOf(Tok(V))));
        V.SetValue(Bi + 1);
        Observer.Observe('indexof_bigint_other', Format(A.IndexOf(Tok(V))));
        V.SetValue(Op::Beta);
        Observer.Observe('indexof_option_beta', Format(A.IndexOf(Tok(V))));
        V.SetValue('42');
        Observer.Observe('indexof_text_42', Format(A.IndexOf(Tok(V))));
        V.SetValue(1);
        Observer.Observe('indexof_int_1', Format(A.IndexOf(Tok(V))));
        V.SetValueToNull();
        Observer.Observe('indexof_null', Format(A.IndexOf(Tok(V))));
        Observer.Expect('indexof_true', '-1');
        Observer.Expect('indexof_false', '-1');
        Observer.Expect('indexof_42', '-1');
        Observer.Expect('indexof_43', '-1');
        Observer.Expect('indexof_hello', '-1');
        Observer.Expect('indexof_HELLO', '-1');
        Observer.Expect('indexof_12_345', '-1');
        Observer.Expect('indexof_12_3450', '-1');
        Observer.Expect('indexof_date', '-1');
        Observer.Expect('indexof_date_other', '-1');
        Observer.Expect('indexof_time', '-1');
        Observer.Expect('indexof_datetime', '-1');
        Observer.Expect('indexof_bigint', '-1');
        Observer.Expect('indexof_bigint_other', '-1');
        Observer.Expect('indexof_option_beta', '-1');
        Observer.Expect('indexof_text_42', '-1');
        Observer.Expect('indexof_int_1', '-1');
        Observer.Expect('indexof_null', '-1');
        Observer.Verify();
    end;

    [Test]
    procedure IndexOf_ContainersAndDuplicates()
    var
        A: JsonArray;
        Inner: JsonArray;
        Obj: JsonObject;
        T: JsonToken;
        Probe: JsonToken;
        PA: JsonArray;
        PO: JsonObject;
    begin
        Inner.ReadFrom('[1,2]');
        Obj.ReadFrom('{"k":"v"}');
        A.Add(7);
        A.Add(Inner);
        A.Add(Obj);
        A.Add(7);
        A.Get(0, T);
        Observer.Observe('indexof_first_7', Format(A.IndexOf(T)));
        A.Get(3, T);
        Observer.Observe('indexof_second_7_token', Format(A.IndexOf(T)));
        A.Get(1, T);
        Observer.Observe('indexof_inner_instance', Format(A.IndexOf(T)));
        A.Get(2, T);
        Observer.Observe('indexof_obj_instance', Format(A.IndexOf(T)));
        PA.ReadFrom('[1,2]');
        Probe := PA.AsToken();
        Observer.Observe('indexof_equal_array_other_instance', Format(A.IndexOf(Probe)));
        PO.ReadFrom('{"k":"v"}');
        Probe := PO.AsToken();
        Observer.Observe('indexof_equal_object_other_instance', Format(A.IndexOf(Probe)));
        PA.ReadFrom('[2,1]');
        Probe := PA.AsToken();
        Observer.Observe('indexof_array_other_order', Format(A.IndexOf(Probe)));
        Clear(A);
        Probe.ReadFrom('7');
        Observer.Observe('indexof_empty_array', Format(A.IndexOf(Probe)));
        Observer.Expect('indexof_first_7', '0');
        Observer.Expect('indexof_second_7_token', '3');
        Observer.Expect('indexof_inner_instance', '1');
        Observer.Expect('indexof_obj_instance', '2');
        Observer.Expect('indexof_equal_array_other_instance', '-1');
        Observer.Expect('indexof_equal_object_other_instance', '-1');
        Observer.Expect('indexof_array_other_order', '-1');
        Observer.Expect('indexof_empty_array', '-1');
        Observer.Verify();
    end;
}
