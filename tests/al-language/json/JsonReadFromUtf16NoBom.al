// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonobject/jsonobject-readfrom-instream-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Temp Blob (System Application); self-contained codeunit 95905
// Probe: ReadFrom(InStream) over UTF-16 little endian bytes without a byte order mark (aldevtools/BusinessCentral.AL.Runner#10597).
// Every second byte is 0. Measured on BC 28.5 first with a standalone app; the corpus CI run of this file measures the other versions.
// BC versions: 27, 28, 29

codeunit 95905 "LT JsU ReadFrom Utf16NoBom"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Fill(var TempBlob: Codeunit "Temp Blob"; Document: Text)
    var
        OutStr: OutStream;
        LineFeed: Text;
        CarriageReturn: Text;
        Tab: Text;
    begin
        LineFeed := ' ';
        LineFeed[1] := 10;
        CarriageReturn := ' ';
        CarriageReturn[1] := 13;
        Tab := ' ';
        Tab[1] := 9;
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF16);
        OutStr.WriteText(Document.Replace('~', LineFeed).Replace('^', Tab).Replace('`', CarriageReturn));
    end;

    local procedure Open(var TempBlob: Codeunit "Temp Blob"; var InStr: InStream; Encoding: Text)
    begin
        case Encoding of
            'UTF8':
                TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
            'UTF16':
                TempBlob.CreateInStream(InStr, TextEncoding::UTF16);
            else
                TempBlob.CreateInStream(InStr);
        end;
    end;

    local procedure ReadObject(Document: Text; Encoding: Text; Form: Text): Text
    var
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        J: JsonObject;
        Out: Text;
    begin
        Fill(TempBlob, Document);
        Open(TempBlob, InStr, Encoding);
        if Form = 'used' then begin
            if not J.ReadFrom(InStr) then
                exit('false ' + GetLastErrorText());
        end else
            if not TryObject(InStr, J) then
                exit('error ' + GetLastErrorText());
        J.WriteTo(Out);
        exit(Out + ' keys=' + Format(J.Keys().Count()) + ' has-a=' + Format(J.Contains('a')) + ' eos=' + Format(InStr.EOS()));
    end;

    [TryFunction]
    local procedure TryObject(var InStr: InStream; var J: JsonObject)
    begin
        J.ReadFrom(InStr);
    end;

    local procedure ReadArray(Document: Text; Encoding: Text; Form: Text): Text
    var
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        J: JsonArray;
        Out: Text;
    begin
        Fill(TempBlob, Document);
        Open(TempBlob, InStr, Encoding);
        if Form = 'used' then begin
            if not J.ReadFrom(InStr) then
                exit('false ' + GetLastErrorText());
        end else
            if not TryArray(InStr, J) then
                exit('error ' + GetLastErrorText());
        J.WriteTo(Out);
        exit(Out + ' eos=' + Format(InStr.EOS()));
    end;

    [TryFunction]
    local procedure TryArray(var InStr: InStream; var J: JsonArray)
    begin
        J.ReadFrom(InStr);
    end;

    local procedure ReadToken(Document: Text; Encoding: Text; Form: Text): Text
    var
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        J: JsonToken;
        Out: Text;
    begin
        Fill(TempBlob, Document);
        Open(TempBlob, InStr, Encoding);
        if Form = 'used' then begin
            if not J.ReadFrom(InStr) then
                exit('false ' + GetLastErrorText());
        end else
            if not TryToken(InStr, J) then
                exit('error ' + GetLastErrorText());
        J.WriteTo(Out);
        exit(Out + ' eos=' + Format(InStr.EOS()));
    end;

    [TryFunction]
    local procedure TryToken(var InStr: InStream; var J: JsonToken)
    begin
        J.ReadFrom(InStr);
    end;

    local procedure ReadValue(Document: Text; Encoding: Text; Form: Text): Text
    var
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        J: JsonValue;
        Out: Text;
    begin
        Fill(TempBlob, Document);
        Open(TempBlob, InStr, Encoding);
        if Form = 'used' then begin
            if not J.ReadFrom(InStr) then
                exit('false ' + GetLastErrorText());
        end else
            if not TryValue(InStr, J) then
                exit('error ' + GetLastErrorText());
        J.WriteTo(Out);
        exit(Out + ' eos=' + Format(InStr.EOS()));
    end;

    [TryFunction]
    local procedure TryValue(var InStr: InStream; var J: JsonValue)
    begin
        J.ReadFrom(InStr);
    end;

    [Test]
    procedure JsonObject_NoBomUtf16_PerEncodingAndForm()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('{"a":1} as UTF8, used', ReadObject('{"a":1}', 'UTF8', 'used'));
        Observer.Observe('{"a":1} as UTF8, statement', ReadObject('{"a":1}', 'UTF8', 'statement'));
        Observer.Observe('{"a":1} as UTF16, used', ReadObject('{"a":1}', 'UTF16', 'used'));
        Observer.Observe('{"a":1} as UTF16, statement', ReadObject('{"a":1}', 'UTF16', 'statement'));
        Observer.Observe('{"a":1} as Default, used', ReadObject('{"a":1}', 'Default', 'used'));
        Observer.Observe('{"a":1} as Default, statement', ReadObject('{"a":1}', 'Default', 'statement'));
        Observer.Observe('{"a":"b"} as UTF8, used', ReadObject('{"a":"b"}', 'UTF8', 'used'));
        Observer.Observe('{"a":"b"} as UTF8, statement', ReadObject('{"a":"b"}', 'UTF8', 'statement'));
        Observer.Observe('{"a":"b"} as UTF16, used', ReadObject('{"a":"b"}', 'UTF16', 'used'));
        Observer.Observe('{"a":"b"} as UTF16, statement', ReadObject('{"a":"b"}', 'UTF16', 'statement'));
        Observer.Observe('{"a":"b"} as Default, used', ReadObject('{"a":"b"}', 'Default', 'used'));
        Observer.Observe('{"a":"b"} as Default, statement', ReadObject('{"a":"b"}', 'Default', 'statement'));
        Observer.Observe('{"a":{"b":[true,null]}} as UTF8, used', ReadObject('{"a":{"b":[true,null]}}', 'UTF8', 'used'));
        Observer.Observe('{"a":{"b":[true,null]}} as UTF8, statement', ReadObject('{"a":{"b":[true,null]}}', 'UTF8', 'statement'));
        Observer.Observe('{"a":{"b":[true,null]}} as UTF16, used', ReadObject('{"a":{"b":[true,null]}}', 'UTF16', 'used'));
        Observer.Observe('{"a":{"b":[true,null]}} as UTF16, statement', ReadObject('{"a":{"b":[true,null]}}', 'UTF16', 'statement'));
        Observer.Observe('{"a":{"b":[true,null]}} as Default, used', ReadObject('{"a":{"b":[true,null]}}', 'Default', 'used'));
        Observer.Observe('{"a":{"b":[true,null]}} as Default, statement', ReadObject('{"a":{"b":[true,null]}}', 'Default', 'statement'));
        Observer.Expect('{"a":1} as UTF8, used', '{"\u0000a\u0000":1} keys=1 has-a=No eos=No');
        Observer.Expect('{"a":1} as UTF8, statement', '{"\u0000a\u0000":1} keys=1 has-a=No eos=No');
        Observer.Expect('{"a":1} as UTF16, used', '{"\u0000a\u0000":1} keys=1 has-a=No eos=No');
        Observer.Expect('{"a":1} as UTF16, statement', '{"\u0000a\u0000":1} keys=1 has-a=No eos=No');
        Observer.Expect('{"a":1} as Default, used', '{"\u0000a\u0000":1} keys=1 has-a=No eos=No');
        Observer.Expect('{"a":1} as Default, statement', '{"\u0000a\u0000":1} keys=1 has-a=No eos=No');
        Observer.Expect('{"a":"b"} as UTF8, used', '{"\u0000a\u0000":"\u0000b\u0000"} keys=1 has-a=No eos=No');
        Observer.Expect('{"a":"b"} as UTF8, statement', '{"\u0000a\u0000":"\u0000b\u0000"} keys=1 has-a=No eos=No');
        Observer.Expect('{"a":"b"} as UTF16, used', '{"\u0000a\u0000":"\u0000b\u0000"} keys=1 has-a=No eos=No');
        Observer.Expect('{"a":"b"} as UTF16, statement', '{"\u0000a\u0000":"\u0000b\u0000"} keys=1 has-a=No eos=No');
        Observer.Expect('{"a":"b"} as Default, used', '{"\u0000a\u0000":"\u0000b\u0000"} keys=1 has-a=No eos=No');
        Observer.Expect('{"a":"b"} as Default, statement', '{"\u0000a\u0000":"\u0000b\u0000"} keys=1 has-a=No eos=No');
        Observer.Expect('{"a":{"b":[true,null]}} as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{"a":{"b":[true,null]}} as UTF8, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('{"a":{"b":[true,null]}} as UTF16, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{"a":{"b":[true,null]}} as UTF16, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('{"a":{"b":[true,null]}} as Default, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{"a":{"b":[true,null]}} as Default, statement', 'error The data does not represent a valid JSON token.');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_NoBomUtf16_PerEncodingAndForm()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('[1,2] as UTF8, used', ReadArray('[1,2]', 'UTF8', 'used'));
        Observer.Observe('[1,2] as UTF8, statement', ReadArray('[1,2]', 'UTF8', 'statement'));
        Observer.Observe('[1,2] as UTF16, used', ReadArray('[1,2]', 'UTF16', 'used'));
        Observer.Observe('[1,2] as UTF16, statement', ReadArray('[1,2]', 'UTF16', 'statement'));
        Observer.Observe('[1,2] as Default, used', ReadArray('[1,2]', 'Default', 'used'));
        Observer.Observe('[1,2] as Default, statement', ReadArray('[1,2]', 'Default', 'statement'));
        Observer.Observe('["b"] as UTF8, used', ReadArray('["b"]', 'UTF8', 'used'));
        Observer.Observe('["b"] as UTF8, statement', ReadArray('["b"]', 'UTF8', 'statement'));
        Observer.Observe('["b"] as UTF16, used', ReadArray('["b"]', 'UTF16', 'used'));
        Observer.Observe('["b"] as UTF16, statement', ReadArray('["b"]', 'UTF16', 'statement'));
        Observer.Observe('["b"] as Default, used', ReadArray('["b"]', 'Default', 'used'));
        Observer.Observe('["b"] as Default, statement', ReadArray('["b"]', 'Default', 'statement'));
        Observer.Observe('[{"a":"b"}] as UTF8, used', ReadArray('[{"a":"b"}]', 'UTF8', 'used'));
        Observer.Observe('[{"a":"b"}] as UTF8, statement', ReadArray('[{"a":"b"}]', 'UTF8', 'statement'));
        Observer.Observe('[{"a":"b"}] as UTF16, used', ReadArray('[{"a":"b"}]', 'UTF16', 'used'));
        Observer.Observe('[{"a":"b"}] as UTF16, statement', ReadArray('[{"a":"b"}]', 'UTF16', 'statement'));
        Observer.Observe('[{"a":"b"}] as Default, used', ReadArray('[{"a":"b"}]', 'Default', 'used'));
        Observer.Observe('[{"a":"b"}] as Default, statement', ReadArray('[{"a":"b"}]', 'Default', 'statement'));
        Observer.Expect('[1,2] as UTF8, used', '[1,2] eos=No');
        Observer.Expect('[1,2] as UTF8, statement', '[1,2] eos=No');
        Observer.Expect('[1,2] as UTF16, used', '[1,2] eos=No');
        Observer.Expect('[1,2] as UTF16, statement', '[1,2] eos=No');
        Observer.Expect('[1,2] as Default, used', '[1,2] eos=No');
        Observer.Expect('[1,2] as Default, statement', '[1,2] eos=No');
        Observer.Expect('["b"] as UTF8, used', '["\u0000b\u0000"] eos=No');
        Observer.Expect('["b"] as UTF8, statement', '["\u0000b\u0000"] eos=No');
        Observer.Expect('["b"] as UTF16, used', '["\u0000b\u0000"] eos=No');
        Observer.Expect('["b"] as UTF16, statement', '["\u0000b\u0000"] eos=No');
        Observer.Expect('["b"] as Default, used', '["\u0000b\u0000"] eos=No');
        Observer.Expect('["b"] as Default, statement', '["\u0000b\u0000"] eos=No');
        Observer.Expect('[{"a":"b"}] as UTF8, used', '[{"\u0000a\u0000":"\u0000b\u0000"}] eos=No');
        Observer.Expect('[{"a":"b"}] as UTF8, statement', '[{"\u0000a\u0000":"\u0000b\u0000"}] eos=No');
        Observer.Expect('[{"a":"b"}] as UTF16, used', '[{"\u0000a\u0000":"\u0000b\u0000"}] eos=No');
        Observer.Expect('[{"a":"b"}] as UTF16, statement', '[{"\u0000a\u0000":"\u0000b\u0000"}] eos=No');
        Observer.Expect('[{"a":"b"}] as Default, used', '[{"\u0000a\u0000":"\u0000b\u0000"}] eos=No');
        Observer.Expect('[{"a":"b"}] as Default, statement', '[{"\u0000a\u0000":"\u0000b\u0000"}] eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_NoBomUtf16_PerEncodingAndForm()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('{"a":1} as UTF8, used', ReadToken('{"a":1}', 'UTF8', 'used'));
        Observer.Observe('{"a":1} as UTF8, statement', ReadToken('{"a":1}', 'UTF8', 'statement'));
        Observer.Observe('{"a":1} as UTF16, used', ReadToken('{"a":1}', 'UTF16', 'used'));
        Observer.Observe('{"a":1} as UTF16, statement', ReadToken('{"a":1}', 'UTF16', 'statement'));
        Observer.Observe('{"a":1} as Default, used', ReadToken('{"a":1}', 'Default', 'used'));
        Observer.Observe('{"a":1} as Default, statement', ReadToken('{"a":1}', 'Default', 'statement'));
        Observer.Observe('{"a":"b"} as UTF8, used', ReadToken('{"a":"b"}', 'UTF8', 'used'));
        Observer.Observe('{"a":"b"} as UTF8, statement', ReadToken('{"a":"b"}', 'UTF8', 'statement'));
        Observer.Observe('{"a":"b"} as UTF16, used', ReadToken('{"a":"b"}', 'UTF16', 'used'));
        Observer.Observe('{"a":"b"} as UTF16, statement', ReadToken('{"a":"b"}', 'UTF16', 'statement'));
        Observer.Observe('{"a":"b"} as Default, used', ReadToken('{"a":"b"}', 'Default', 'used'));
        Observer.Observe('{"a":"b"} as Default, statement', ReadToken('{"a":"b"}', 'Default', 'statement'));
        Observer.Observe('"b" as UTF8, used', ReadToken('"b"', 'UTF8', 'used'));
        Observer.Observe('"b" as UTF8, statement', ReadToken('"b"', 'UTF8', 'statement'));
        Observer.Observe('"b" as UTF16, used', ReadToken('"b"', 'UTF16', 'used'));
        Observer.Observe('"b" as UTF16, statement', ReadToken('"b"', 'UTF16', 'statement'));
        Observer.Observe('"b" as Default, used', ReadToken('"b"', 'Default', 'used'));
        Observer.Observe('"b" as Default, statement', ReadToken('"b"', 'Default', 'statement'));
        Observer.Observe('[1,2] as UTF8, used', ReadToken('[1,2]', 'UTF8', 'used'));
        Observer.Observe('[1,2] as UTF8, statement', ReadToken('[1,2]', 'UTF8', 'statement'));
        Observer.Observe('[1,2] as UTF16, used', ReadToken('[1,2]', 'UTF16', 'used'));
        Observer.Observe('[1,2] as UTF16, statement', ReadToken('[1,2]', 'UTF16', 'statement'));
        Observer.Observe('[1,2] as Default, used', ReadToken('[1,2]', 'Default', 'used'));
        Observer.Observe('[1,2] as Default, statement', ReadToken('[1,2]', 'Default', 'statement'));
        Observer.Observe('1 as UTF8, used', ReadToken('1', 'UTF8', 'used'));
        Observer.Observe('1 as UTF8, statement', ReadToken('1', 'UTF8', 'statement'));
        Observer.Observe('1 as UTF16, used', ReadToken('1', 'UTF16', 'used'));
        Observer.Observe('1 as UTF16, statement', ReadToken('1', 'UTF16', 'statement'));
        Observer.Observe('1 as Default, used', ReadToken('1', 'Default', 'used'));
        Observer.Observe('1 as Default, statement', ReadToken('1', 'Default', 'statement'));
        Observer.Expect('{"a":1} as UTF8, used', '{"\u0000a\u0000":1} eos=No');
        Observer.Expect('{"a":1} as UTF8, statement', '{"\u0000a\u0000":1} eos=No');
        Observer.Expect('{"a":1} as UTF16, used', '{"\u0000a\u0000":1} eos=No');
        Observer.Expect('{"a":1} as UTF16, statement', '{"\u0000a\u0000":1} eos=No');
        Observer.Expect('{"a":1} as Default, used', '{"\u0000a\u0000":1} eos=No');
        Observer.Expect('{"a":1} as Default, statement', '{"\u0000a\u0000":1} eos=No');
        Observer.Expect('{"a":"b"} as UTF8, used', '{"\u0000a\u0000":"\u0000b\u0000"} eos=No');
        Observer.Expect('{"a":"b"} as UTF8, statement', '{"\u0000a\u0000":"\u0000b\u0000"} eos=No');
        Observer.Expect('{"a":"b"} as UTF16, used', '{"\u0000a\u0000":"\u0000b\u0000"} eos=No');
        Observer.Expect('{"a":"b"} as UTF16, statement', '{"\u0000a\u0000":"\u0000b\u0000"} eos=No');
        Observer.Expect('{"a":"b"} as Default, used', '{"\u0000a\u0000":"\u0000b\u0000"} eos=No');
        Observer.Expect('{"a":"b"} as Default, statement', '{"\u0000a\u0000":"\u0000b\u0000"} eos=No');
        Observer.Expect('"b" as UTF8, used', '"\u0000b\u0000" eos=No');
        Observer.Expect('"b" as UTF8, statement', '"\u0000b\u0000" eos=No');
        Observer.Expect('"b" as UTF16, used', '"\u0000b\u0000" eos=No');
        Observer.Expect('"b" as UTF16, statement', '"\u0000b\u0000" eos=No');
        Observer.Expect('"b" as Default, used', '"\u0000b\u0000" eos=No');
        Observer.Expect('"b" as Default, statement', '"\u0000b\u0000" eos=No');
        Observer.Expect('[1,2] as UTF8, used', '[1,2] eos=No');
        Observer.Expect('[1,2] as UTF8, statement', '[1,2] eos=No');
        Observer.Expect('[1,2] as UTF16, used', '[1,2] eos=No');
        Observer.Expect('[1,2] as UTF16, statement', '[1,2] eos=No');
        Observer.Expect('[1,2] as Default, used', '[1,2] eos=No');
        Observer.Expect('[1,2] as Default, statement', '[1,2] eos=No');
        Observer.Expect('1 as UTF8, used', '1 eos=No');
        Observer.Expect('1 as UTF8, statement', '1 eos=No');
        Observer.Expect('1 as UTF16, used', '1 eos=No');
        Observer.Expect('1 as UTF16, statement', '1 eos=No');
        Observer.Expect('1 as Default, used', '1 eos=No');
        Observer.Expect('1 as Default, statement', '1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_NoBomUtf16_PerEncodingAndForm()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1 as UTF8, used', ReadValue('1', 'UTF8', 'used'));
        Observer.Observe('1 as UTF8, statement', ReadValue('1', 'UTF8', 'statement'));
        Observer.Observe('1 as UTF16, used', ReadValue('1', 'UTF16', 'used'));
        Observer.Observe('1 as UTF16, statement', ReadValue('1', 'UTF16', 'statement'));
        Observer.Observe('1 as Default, used', ReadValue('1', 'Default', 'used'));
        Observer.Observe('1 as Default, statement', ReadValue('1', 'Default', 'statement'));
        Observer.Observe('"b" as UTF8, used', ReadValue('"b"', 'UTF8', 'used'));
        Observer.Observe('"b" as UTF8, statement', ReadValue('"b"', 'UTF8', 'statement'));
        Observer.Observe('"b" as UTF16, used', ReadValue('"b"', 'UTF16', 'used'));
        Observer.Observe('"b" as UTF16, statement', ReadValue('"b"', 'UTF16', 'statement'));
        Observer.Observe('"b" as Default, used', ReadValue('"b"', 'Default', 'used'));
        Observer.Observe('"b" as Default, statement', ReadValue('"b"', 'Default', 'statement'));
        Observer.Observe('true as UTF8, used', ReadValue('true', 'UTF8', 'used'));
        Observer.Observe('true as UTF8, statement', ReadValue('true', 'UTF8', 'statement'));
        Observer.Observe('true as UTF16, used', ReadValue('true', 'UTF16', 'used'));
        Observer.Observe('true as UTF16, statement', ReadValue('true', 'UTF16', 'statement'));
        Observer.Observe('true as Default, used', ReadValue('true', 'Default', 'used'));
        Observer.Observe('true as Default, statement', ReadValue('true', 'Default', 'statement'));
        Observer.Observe('null as UTF8, used', ReadValue('null', 'UTF8', 'used'));
        Observer.Observe('null as UTF8, statement', ReadValue('null', 'UTF8', 'statement'));
        Observer.Observe('null as UTF16, used', ReadValue('null', 'UTF16', 'used'));
        Observer.Observe('null as UTF16, statement', ReadValue('null', 'UTF16', 'statement'));
        Observer.Observe('null as Default, used', ReadValue('null', 'Default', 'used'));
        Observer.Observe('null as Default, statement', ReadValue('null', 'Default', 'statement'));
        Observer.Expect('1 as UTF8, used', '1 eos=No');
        Observer.Expect('1 as UTF8, statement', '1 eos=No');
        Observer.Expect('1 as UTF16, used', '1 eos=No');
        Observer.Expect('1 as UTF16, statement', '1 eos=No');
        Observer.Expect('1 as Default, used', '1 eos=No');
        Observer.Expect('1 as Default, statement', '1 eos=No');
        Observer.Expect('"b" as UTF8, used', '"\u0000b\u0000" eos=No');
        Observer.Expect('"b" as UTF8, statement', '"\u0000b\u0000" eos=No');
        Observer.Expect('"b" as UTF16, used', '"\u0000b\u0000" eos=No');
        Observer.Expect('"b" as UTF16, statement', '"\u0000b\u0000" eos=No');
        Observer.Expect('"b" as Default, used', '"\u0000b\u0000" eos=No');
        Observer.Expect('"b" as Default, statement', '"\u0000b\u0000" eos=No');
        Observer.Expect('true as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('true as UTF8, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('true as UTF16, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('true as UTF16, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('true as Default, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('true as Default, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('null as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('null as UTF8, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('null as UTF16, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('null as UTF16, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('null as Default, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('null as Default, statement', 'error The data does not represent a valid JSON token.');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_NoBomUtf16_TokenShapes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('{"a": 1} as UTF8, used', ReadObject('{"a": 1}', 'UTF8', 'used'));
        Observer.Observe('{~"a"~:~"x y"~} as UTF8, used', ReadObject('{~"a"~:~"x y"~}', 'UTF8', 'used'));
        Observer.Observe('{"a":{"b":1}} as UTF8, used', ReadObject('{"a":{"b":1}}', 'UTF8', 'used'));
        Observer.Observe('{} as UTF8, used', ReadObject('{}', 'UTF8', 'used'));
        Observer.Observe('{"a":-1.5,"b":[]} as UTF8, used', ReadObject('{"a":-1.5,"b":[]}', 'UTF8', 'used'));
        Observer.Observe('{"a":""} as UTF8, used', ReadObject('{"a":""}', 'UTF8', 'used'));
        Observer.Observe('{"a":false} as UTF8, used', ReadObject('{"a":false}', 'UTF8', 'used'));
        Observer.Observe('{"a":"\""} as UTF8, used', ReadObject('{"a":"\""}', 'UTF8', 'used'));
        Observer.Observe('{"a":"\n"} as UTF8, used', ReadObject('{"a":"\n"}', 'UTF8', 'used'));
        Observer.Observe('{"a":1}~ as UTF8, used', ReadObject('{"a":1}~', 'UTF8', 'used'));
        Observer.Observe('{"a":2.50,"b":1E2} as UTF8, used', ReadObject('{"a":2.50,"b":1E2}', 'UTF8', 'used'));
        Observer.Expect('{"a": 1} as UTF8, used', '{"\u0000a\u0000":1} keys=1 has-a=No eos=No');
        Observer.Expect('{~"a"~:~"x y"~} as UTF8, used', '{"\u0000a\u0000":"\u0000x\u0000 \u0000y\u0000"} keys=1 has-a=No eos=No');
        Observer.Expect('{"a":{"b":1}} as UTF8, used', '{"\u0000a\u0000":{"\u0000b\u0000":1}} keys=1 has-a=No eos=No');
        Observer.Expect('{} as UTF8, used', '{} keys=0 has-a=No eos=No');
        Observer.Expect('{"a":-1.5,"b":[]} as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{"a":""} as UTF8, used', '{"\u0000a\u0000":"\u0000"} keys=1 has-a=No eos=No');
        Observer.Expect('{"a":false} as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{"a":"\""} as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{"a":"\n"} as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{"a":1}~ as UTF8, used', '{"\u0000a\u0000":1} keys=1 has-a=No eos=No');
        Observer.Expect('{"a":2.50,"b":1E2} as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_NoBomUtf16_TokenShapes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('[] as UTF8, used', ReadArray('[]', 'UTF8', 'used'));
        Observer.Observe('[ 1 , 2 ] as UTF8, used', ReadArray('[ 1 , 2 ]', 'UTF8', 'used'));
        Observer.Observe('[false] as UTF8, used', ReadArray('[false]', 'UTF8', 'used'));
        Observer.Observe('[true] as UTF8, used', ReadArray('[true]', 'UTF8', 'used'));
        Observer.Observe('[-1] as UTF8, used', ReadArray('[-1]', 'UTF8', 'used'));
        Observer.Expect('[] as UTF8, used', '[] eos=No');
        Observer.Expect('[ 1 , 2 ] as UTF8, used', '[1,2] eos=No');
        Observer.Expect('[false] as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('[true] as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('[-1] as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_NoBomUtf16_TokenShapes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('false as UTF8, used', ReadToken('false', 'UTF8', 'used'));
        Observer.Observe('true as UTF8, used', ReadToken('true', 'UTF8', 'used'));
        Observer.Observe('null as UTF8, used', ReadToken('null', 'UTF8', 'used'));
        Observer.Observe(' {"a":1} as UTF8, used', ReadToken(' {"a":1}', 'UTF8', 'used'));
        Observer.Observe('{"a":1} x as UTF8, used', ReadToken('{"a":1} x', 'UTF8', 'used'));
        Observer.Expect('false as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('true as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('null as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect(' {"a":1} as UTF8, used', '{"\u0000a\u0000":1} eos=No');
        Observer.Expect('{"a":1} x as UTF8, used', '{"\u0000a\u0000":1} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_NoBomUtf16_TokenShapes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('false as UTF8, used', ReadValue('false', 'UTF8', 'used'));
        Observer.Observe('-1.5 as UTF8, used', ReadValue('-1.5', 'UTF8', 'used'));
        Observer.Observe(' 1 as UTF8, used', ReadValue(' 1', 'UTF8', 'used'));
        Observer.Observe(' "b" as UTF8, used', ReadValue(' "b"', 'UTF8', 'used'));
        Observer.Expect('false as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('-1.5 as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect(' 1 as UTF8, used', '1 eos=No');
        Observer.Expect(' "b" as UTF8, used', '"\u0000b\u0000" eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_NoBomUtf16_NumbersAndBlanks()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('{"a":12} as UTF8, used', ReadObject('{"a":12}', 'UTF8', 'used'));
        Observer.Observe('{^"a"^:^1^} as UTF8, used', ReadObject('{^"a"^:^1^}', 'UTF8', 'used'));
        Observer.Observe('{`"a"`:`1`} as UTF8, used', ReadObject('{`"a"`:`1`}', 'UTF8', 'used'));
        Observer.Observe('{"a-B_9.!":"-1.5 true"} as UTF8, used', ReadObject('{"a-B_9.!":"-1.5 true"}', 'UTF8', 'used'));
        Observer.Observe('{"":1} as UTF8, used', ReadObject('{"":1}', 'UTF8', 'used'));
        Observer.Expect('{"a":12} as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{^"a"^:^1^} as UTF8, used', '{"\u0000a\u0000":1} keys=1 has-a=No eos=No');
        Observer.Expect('{`"a"`:`1`} as UTF8, used', '{"\u0000a\u0000":1} keys=1 has-a=No eos=No');
        Observer.Expect('{"a-B_9.!":"-1.5 true"} as UTF8, used', '{"\u0000a\u0000-\u0000B\u0000_\u00009\u0000.\u0000!\u0000":"\u0000-\u00001\u0000.\u00005\u0000 \u0000t\u0000r\u0000u\u0000e\u0000"} keys=1 has-a=No eos=No');
        Observer.Expect('{"":1} as UTF8, used', '{"\u0000":1} keys=1 has-a=No eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_NoBomUtf16_NumbersAndBlanks()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('[12] as UTF8, used', ReadArray('[12]', 'UTF8', 'used'));
        Observer.Observe('[2.5] as UTF8, used', ReadArray('[2.5]', 'UTF8', 'used'));
        Observer.Observe('[1E2] as UTF8, used', ReadArray('[1E2]', 'UTF8', 'used'));
        Observer.Observe('[1,[2,{"b":3}]] as UTF8, used', ReadArray('[1,[2,{"b":3}]]', 'UTF8', 'used'));
        Observer.Observe('[''a''] as UTF8, used', ReadArray('[''a'']', 'UTF8', 'used'));
        Observer.Expect('[12] as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('[2.5] as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('[1E2] as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('[1,[2,{"b":3}]] as UTF8, used', '[1,[2,{"\u0000b\u0000":3}]] eos=No');
        Observer.Expect('[''a''] as UTF8, used', '["\u0000a\u0000"] eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_NoBomUtf16_NumbersAndBlanks()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('12 as UTF8, used', ReadToken('12', 'UTF8', 'used'));
        Observer.Observe('2.5 as UTF8, used', ReadToken('2.5', 'UTF8', 'used'));
        Observer.Expect('12 as UTF8, used', '1 eos=No');
        Observer.Expect('2.5 as UTF8, used', '2 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_NoBomUtf16_NumbersAndBlanks()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('12 as UTF8, used', ReadValue('12', 'UTF8', 'used'));
        Observer.Observe('2.5 as UTF8, used', ReadValue('2.5', 'UTF8', 'used'));
        Observer.Observe('1E2 as UTF8, used', ReadValue('1E2', 'UTF8', 'used'));
        Observer.Observe('-1 as UTF8, used', ReadValue('-1', 'UTF8', 'used'));
        Observer.Observe('1  as UTF8, used', ReadValue('1 ', 'UTF8', 'used'));
        Observer.Observe('1x as UTF8, used', ReadValue('1x', 'UTF8', 'used'));
        Observer.Observe(' as UTF8, used', ReadValue('', 'UTF8', 'used'));
        Observer.Expect('12 as UTF8, used', '1 eos=No');
        Observer.Expect('2.5 as UTF8, used', '2 eos=No');
        Observer.Expect('1E2 as UTF8, used', '1 eos=No');
        Observer.Expect('-1 as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('1  as UTF8, used', '1 eos=No');
        Observer.Expect('1x as UTF8, used', '1 eos=No');
        Observer.Expect(' as UTF8, used', 'false The data does not represent a valid JSON token.');
        Observer.Verify();
    end;
}
