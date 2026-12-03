// Observe-only probes (writer A). Rows: JSON WriteTo compact, ReadFrom wrong kind, Add copy/share, Path, ISO reads,
// typed getter errors, exponent floats, Duration/Time/DateTime values, YAML.
codeunit 56361 "PA Json Contracts WriteTo"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure WriteTo_CompactShape()
    var
        O: Codeunit "Probe Observer";
        Obj: JsonObject;
        Inner: JsonObject;
        Arr: JsonArray;
        Txt: Text;
    begin
        Inner.Add('z', 1);
        Inner.Add('a', 'x');
        Arr.Add(1);
        Arr.Add('two');
        Arr.Add(true);
        Arr.Add(Inner);
        Obj.Add('b', 'bee');
        Obj.Add('a', Arr);
        Obj.Add('c', 1.5);
        Obj.Add('d', false);
        Obj.Add('empty_obj', Inner);
        Obj.WriteTo(Txt);
        O.Observe('object', Txt);
        Arr.WriteTo(Txt);
        O.Observe('array', Txt);
        O.Expect('object', '{"b":"bee","a":[1,"two",true,{"z":1,"a":"x"}],"c":1.5,"d":false,"empty_obj":{"z":1,"a":"x"}}');
        O.Expect('array', '[1,"two",true,{"z":1,"a":"x"}]');
        O.Verify();
    end;

    [Test]
    procedure WriteTo_StringEscapes()
    var
        O: Codeunit "Probe Observer";
        Obj: JsonObject;
        Txt: Text;
        Nl: Text;
    begin
        Nl[1] := 10;
        Obj.Add('quote', 'a"b');
        Obj.Add('backslash', 'a\b');
        Obj.Add('newline', 'a' + Nl + 'b');
        Obj.Add('angle', '<a>&''x''');
        Obj.Add('umlaut', 'äö€');
        Obj.Add('slash', 'a/b');
        Obj.Add('key"with quote', 1);
        Obj.Add('', 'emptykey');
        Obj.WriteTo(Txt);
        O.Observe('escaped', Txt);
        O.Expect('escaped', '{"quote":"a\"b","backslash":"a\\b","newline":"a\nb","angle":"<a>&''x''","umlaut":"äö€","slash":"a/b","key\"with quote":1,"":"emptykey"}');
        O.Verify();
    end;

    [Test]
    procedure WriteTo_NumberForms()
    var
        O: Codeunit "Probe Observer";
        Arr: JsonArray;
        Txt: Text;
        D: Decimal;
        B: BigInteger;
    begin
        Arr.Add(1.0);
        Arr.Add(1.50);
        Arr.Add(0.0001);
        Arr.Add(0.00001);
        Arr.Add(0.000000001);
        Arr.Add(123456789012345.0);
        Arr.Add(1234567890123456.0);
        Arr.Add(12345678901234567890.0);
        Arr.Add(-0.5);
        Arr.Add(0);
        Evaluate(B, '9223372036854775807');
        Arr.Add(B);
        D := 1;
        D := D / 3;
        Arr.Add(D);
        Arr.WriteTo(Txt);
        O.Observe('numbers', Txt);
        O.Expect('numbers', '[1.0,1.50,0.0001,0.00001,0.000000001,123456789012345.0,1234567890123456.0,12345678901234567900.0,-0.5,0,9223372036854775807,0.333333333333333333]');
        O.Verify();
    end;
}
