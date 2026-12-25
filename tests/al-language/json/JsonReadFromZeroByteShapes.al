// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonobject/jsonobject-readfrom-instream-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Temp Blob (System Application); self-contained codeunit 95906
// Probe: ReadFrom(InStream) on streams that hold zero bytes (aldevtools/BusinessCentral.AL.Runner#10597): the number and word
// forms outside strict JSON, unquoted keys, single quotes and control characters next to a zero byte.
// Each case is written by OutStream.Write(Text) ('text') or byte by byte ('bytes': ~ is a zero byte, ^ a line feed,
// | a tab, & the character 1, ` the character 31). Measured on BC 28.5 first with a standalone app.
// BC versions: 27, 28, 29

codeunit 95906 "LT JsZ ReadFrom ZeroByte"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Fill(var TempBlob: Codeunit "Temp Blob"; Document: Text; Written: Text)
    var
        OutStr: OutStream;
        Index: Integer;
        CharCode: Integer;
        B: Byte;
    begin
        TempBlob.CreateOutStream(OutStr);
        if Written = 'text' then begin
            OutStr.Write(Document);
            exit;
        end;
        for Index := 1 to StrLen(Document) do begin
            CharCode := Document[Index];
            case CopyStr(Document, Index, 1) of
                '~':
                    CharCode := 0;
                '^':
                    CharCode := 10;
                '|':
                    CharCode := 9;
                '&':
                    CharCode := 1;
                '`':
                    CharCode := 31;
            end;
            B := CharCode;
            OutStr.Write(B);
        end;
    end;

    local procedure ReadObject(Document: Text; Written: Text; Form: Text): Text
    var
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        J: JsonObject;
        Out: Text;
    begin
        Fill(TempBlob, Document, Written);
        TempBlob.CreateInStream(InStr);
        ClearLastError();
        if Form = 'used' then begin
            if not J.ReadFrom(InStr) then
                exit('false ' + GetLastErrorText());
        end else
            if not TryObject(InStr, J) then
                exit('error ' + GetLastErrorText());
        J.WriteTo(Out);
        exit(Out);
    end;

    [TryFunction]
    local procedure TryObject(var InStr: InStream; var J: JsonObject)
    begin
        J.ReadFrom(InStr);
    end;

    local procedure ReadArray(Document: Text; Written: Text; Form: Text): Text
    var
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        J: JsonArray;
        Out: Text;
    begin
        Fill(TempBlob, Document, Written);
        TempBlob.CreateInStream(InStr);
        ClearLastError();
        if Form = 'used' then begin
            if not J.ReadFrom(InStr) then
                exit('false ' + GetLastErrorText());
        end else
            if not TryArray(InStr, J) then
                exit('error ' + GetLastErrorText());
        J.WriteTo(Out);
        exit(Out);
    end;

    [TryFunction]
    local procedure TryArray(var InStr: InStream; var J: JsonArray)
    begin
        J.ReadFrom(InStr);
    end;

    local procedure ReadToken(Document: Text; Written: Text; Form: Text): Text
    var
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        J: JsonToken;
        Out: Text;
    begin
        Fill(TempBlob, Document, Written);
        TempBlob.CreateInStream(InStr);
        ClearLastError();
        if Form = 'used' then begin
            if not J.ReadFrom(InStr) then
                exit('false ' + GetLastErrorText());
        end else
            if not TryToken(InStr, J) then
                exit('error ' + GetLastErrorText());
        J.WriteTo(Out);
        exit(Out);
    end;

    [TryFunction]
    local procedure TryToken(var InStr: InStream; var J: JsonToken)
    begin
        J.ReadFrom(InStr);
    end;

    local procedure ReadValue(Document: Text; Written: Text; Form: Text): Text
    var
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        J: JsonValue;
        Out: Text;
    begin
        Fill(TempBlob, Document, Written);
        TempBlob.CreateInStream(InStr);
        ClearLastError();
        if Form = 'used' then begin
            if not J.ReadFrom(InStr) then
                exit('false ' + GetLastErrorText());
        end else
            if not TryValue(InStr, J) then
                exit('error ' + GetLastErrorText());
        J.WriteTo(Out);
        exit(Out);
    end;

    [TryFunction]
    local procedure TryValue(var InStr: InStream; var J: JsonValue)
    begin
        J.ReadFrom(InStr);
    end;

    [Test]
    procedure JsonObject_ZeroByte_Text_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('{"a":.5} text, used', ReadObject('{"a":.5}', 'text', 'used'));
        Observer.Observe('{"a":.5} text, statement', ReadObject('{"a":.5}', 'text', 'statement'));
        Observer.Observe('{"a":5.} text, used', ReadObject('{"a":5.}', 'text', 'used'));
        Observer.Observe('{"a":5.} text, statement', ReadObject('{"a":5.}', 'text', 'statement'));
        Observer.Observe('{"a":0x10} text, used', ReadObject('{"a":0x10}', 'text', 'used'));
        Observer.Observe('{"a":0x10} text, statement', ReadObject('{"a":0x10}', 'text', 'statement'));
        Observer.Observe('{"a":-Infinity} text, used', ReadObject('{"a":-Infinity}', 'text', 'used'));
        Observer.Observe('{"a":-Infinity} text, statement', ReadObject('{"a":-Infinity}', 'text', 'statement'));
        Observer.Observe('{"a":undefined} text, used', ReadObject('{"a":undefined}', 'text', 'used'));
        Observer.Observe('{"a":undefined} text, statement', ReadObject('{"a":undefined}', 'text', 'statement'));
        Observer.Observe('{,"a":1} text, used', ReadObject('{,"a":1}', 'text', 'used'));
        Observer.Observe('{,"a":1} text, statement', ReadObject('{,"a":1}', 'text', 'statement'));
        Observer.Observe('{"a":[,1]} text, used', ReadObject('{"a":[,1]}', 'text', 'used'));
        Observer.Observe('{"a":[,1]} text, statement', ReadObject('{"a":[,1]}', 'text', 'statement'));
        Observer.Observe('{"a":1.} text, used', ReadObject('{"a":1.}', 'text', 'used'));
        Observer.Observe('{"a":1.} text, statement', ReadObject('{"a":1.}', 'text', 'statement'));
        Observer.Observe('{"a":Infinity} text, used', ReadObject('{"a":Infinity}', 'text', 'used'));
        Observer.Observe('{"a":Infinity} text, statement', ReadObject('{"a":Infinity}', 'text', 'statement'));
        Observer.Observe('{"a":NaN} text, used', ReadObject('{"a":NaN}', 'text', 'used'));
        Observer.Observe('{"a":NaN} text, statement', ReadObject('{"a":NaN}', 'text', 'statement'));
        Observer.Observe('{"a":-.5} text, used', ReadObject('{"a":-.5}', 'text', 'used'));
        Observer.Observe('{"a":-.5} text, statement', ReadObject('{"a":-.5}', 'text', 'statement'));
        Observer.Observe('{"a":-5.} text, used', ReadObject('{"a":-5.}', 'text', 'used'));
        Observer.Observe('{"a":-5.} text, statement', ReadObject('{"a":-5.}', 'text', 'statement'));
        Observer.Expect('{"a":.5} text, used', '{"a":0.5}');
        Observer.Expect('{"a":.5} text, statement', '{"a":0.5}');
        Observer.Expect('{"a":5.} text, used', '{"a":5.0}');
        Observer.Expect('{"a":5.} text, statement', '{"a":5.0}');
        Observer.Expect('{"a":0x10} text, used', '{"a":16}');
        Observer.Expect('{"a":0x10} text, statement', '{"a":16}');
        Observer.Expect('{"a":-Infinity} text, used', '{"a":"-Infinity"}');
        Observer.Expect('{"a":-Infinity} text, statement', '{"a":"-Infinity"}');
        Observer.Expect('{"a":undefined} text, used', '{"a":undefined}');
        Observer.Expect('{"a":undefined} text, statement', '{"a":undefined}');
        Observer.Expect('{,"a":1} text, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{,"a":1} text, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('{"a":[,1]} text, used', '{"a":[undefined,1]}');
        Observer.Expect('{"a":[,1]} text, statement', '{"a":[undefined,1]}');
        Observer.Expect('{"a":1.} text, used', '{"a":1.0}');
        Observer.Expect('{"a":1.} text, statement', '{"a":1.0}');
        Observer.Expect('{"a":Infinity} text, used', '{"a":"Infinity"}');
        Observer.Expect('{"a":Infinity} text, statement', '{"a":"Infinity"}');
        Observer.Expect('{"a":NaN} text, used', '{"a":"NaN"}');
        Observer.Expect('{"a":NaN} text, statement', '{"a":"NaN"}');
        Observer.Expect('{"a":-.5} text, used', '{"a":-0.5}');
        Observer.Expect('{"a":-.5} text, statement', '{"a":-0.5}');
        Observer.Expect('{"a":-5.} text, used', '{"a":-5.0}');
        Observer.Expect('{"a":-5.} text, statement', '{"a":-5.0}');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ZeroByte_Text_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('{"a":-0x10} text, used', ReadObject('{"a":-0x10}', 'text', 'used'));
        Observer.Observe('{"a":-0x10} text, statement', ReadObject('{"a":-0x10}', 'text', 'statement'));
        Observer.Observe('{"a":+1} text, used', ReadObject('{"a":+1}', 'text', 'used'));
        Observer.Observe('{"a":+1} text, statement', ReadObject('{"a":+1}', 'text', 'statement'));
        Observer.Observe('{"a":+Infinity} text, used', ReadObject('{"a":+Infinity}', 'text', 'used'));
        Observer.Observe('{"a":+Infinity} text, statement', ReadObject('{"a":+Infinity}', 'text', 'statement'));
        Observer.Expect('{"a":-0x10} text, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{"a":-0x10} text, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('{"a":+1} text, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{"a":+1} text, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('{"a":+Infinity} text, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{"a":+Infinity} text, statement', 'error The data does not represent a valid JSON token.');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_ZeroByte_Text_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('[.5] text, used', ReadArray('[.5]', 'text', 'used'));
        Observer.Observe('[.5] text, statement', ReadArray('[.5]', 'text', 'statement'));
        Observer.Observe('[5.] text, used', ReadArray('[5.]', 'text', 'used'));
        Observer.Observe('[5.] text, statement', ReadArray('[5.]', 'text', 'statement'));
        Observer.Observe('[0x10] text, used', ReadArray('[0x10]', 'text', 'used'));
        Observer.Observe('[0x10] text, statement', ReadArray('[0x10]', 'text', 'statement'));
        Observer.Observe('[-Infinity] text, used', ReadArray('[-Infinity]', 'text', 'used'));
        Observer.Observe('[-Infinity] text, statement', ReadArray('[-Infinity]', 'text', 'statement'));
        Observer.Observe('[undefined] text, used', ReadArray('[undefined]', 'text', 'used'));
        Observer.Observe('[undefined] text, statement', ReadArray('[undefined]', 'text', 'statement'));
        Observer.Observe('[,1] text, used', ReadArray('[,1]', 'text', 'used'));
        Observer.Observe('[,1] text, statement', ReadArray('[,1]', 'text', 'statement'));
        Observer.Observe('[1.] text, used', ReadArray('[1.]', 'text', 'used'));
        Observer.Observe('[1.] text, statement', ReadArray('[1.]', 'text', 'statement'));
        Observer.Observe('[Infinity] text, used', ReadArray('[Infinity]', 'text', 'used'));
        Observer.Observe('[Infinity] text, statement', ReadArray('[Infinity]', 'text', 'statement'));
        Observer.Observe('[NaN] text, used', ReadArray('[NaN]', 'text', 'used'));
        Observer.Observe('[NaN] text, statement', ReadArray('[NaN]', 'text', 'statement'));
        Observer.Observe('[-.5] text, used', ReadArray('[-.5]', 'text', 'used'));
        Observer.Observe('[-.5] text, statement', ReadArray('[-.5]', 'text', 'statement'));
        Observer.Observe('[-5.] text, used', ReadArray('[-5.]', 'text', 'used'));
        Observer.Observe('[-5.] text, statement', ReadArray('[-5.]', 'text', 'statement'));
        Observer.Observe('[-0x10] text, used', ReadArray('[-0x10]', 'text', 'used'));
        Observer.Observe('[-0x10] text, statement', ReadArray('[-0x10]', 'text', 'statement'));
        Observer.Expect('[.5] text, used', '[0.5]');
        Observer.Expect('[.5] text, statement', '[0.5]');
        Observer.Expect('[5.] text, used', '[5.0]');
        Observer.Expect('[5.] text, statement', '[5.0]');
        Observer.Expect('[0x10] text, used', '[16]');
        Observer.Expect('[0x10] text, statement', '[16]');
        Observer.Expect('[-Infinity] text, used', '["-Infinity"]');
        Observer.Expect('[-Infinity] text, statement', '["-Infinity"]');
        Observer.Expect('[undefined] text, used', '[undefined]');
        Observer.Expect('[undefined] text, statement', '[undefined]');
        Observer.Expect('[,1] text, used', '[undefined,1]');
        Observer.Expect('[,1] text, statement', '[undefined,1]');
        Observer.Expect('[1.] text, used', '[1.0]');
        Observer.Expect('[1.] text, statement', '[1.0]');
        Observer.Expect('[Infinity] text, used', '["Infinity"]');
        Observer.Expect('[Infinity] text, statement', '["Infinity"]');
        Observer.Expect('[NaN] text, used', '["NaN"]');
        Observer.Expect('[NaN] text, statement', '["NaN"]');
        Observer.Expect('[-.5] text, used', '[-0.5]');
        Observer.Expect('[-.5] text, statement', '[-0.5]');
        Observer.Expect('[-5.] text, used', '[-5.0]');
        Observer.Expect('[-5.] text, statement', '[-5.0]');
        Observer.Expect('[-0x10] text, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('[-0x10] text, statement', 'error The data does not represent a valid JSON token.');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_ZeroByte_Text_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('[+1] text, used', ReadArray('[+1]', 'text', 'used'));
        Observer.Observe('[+1] text, statement', ReadArray('[+1]', 'text', 'statement'));
        Observer.Observe('[+Infinity] text, used', ReadArray('[+Infinity]', 'text', 'used'));
        Observer.Observe('[+Infinity] text, statement', ReadArray('[+Infinity]', 'text', 'statement'));
        Observer.Expect('[+1] text, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('[+1] text, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('[+Infinity] text, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('[+Infinity] text, statement', 'error The data does not represent a valid JSON token.');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ZeroByte_Text_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('.5 text, used', ReadToken('.5', 'text', 'used'));
        Observer.Observe('.5 text, statement', ReadToken('.5', 'text', 'statement'));
        Observer.Observe('{"a":.5} text, used', ReadToken('{"a":.5}', 'text', 'used'));
        Observer.Observe('{"a":.5} text, statement', ReadToken('{"a":.5}', 'text', 'statement'));
        Observer.Observe('[.5] text, used', ReadToken('[.5]', 'text', 'used'));
        Observer.Observe('[.5] text, statement', ReadToken('[.5]', 'text', 'statement'));
        Observer.Observe('5. text, used', ReadToken('5.', 'text', 'used'));
        Observer.Observe('5. text, statement', ReadToken('5.', 'text', 'statement'));
        Observer.Observe('{"a":5.} text, used', ReadToken('{"a":5.}', 'text', 'used'));
        Observer.Observe('{"a":5.} text, statement', ReadToken('{"a":5.}', 'text', 'statement'));
        Observer.Observe('[5.] text, used', ReadToken('[5.]', 'text', 'used'));
        Observer.Observe('[5.] text, statement', ReadToken('[5.]', 'text', 'statement'));
        Observer.Observe('0x10 text, used', ReadToken('0x10', 'text', 'used'));
        Observer.Observe('0x10 text, statement', ReadToken('0x10', 'text', 'statement'));
        Observer.Observe('{"a":0x10} text, used', ReadToken('{"a":0x10}', 'text', 'used'));
        Observer.Observe('{"a":0x10} text, statement', ReadToken('{"a":0x10}', 'text', 'statement'));
        Observer.Observe('[0x10] text, used', ReadToken('[0x10]', 'text', 'used'));
        Observer.Observe('[0x10] text, statement', ReadToken('[0x10]', 'text', 'statement'));
        Observer.Observe('-Infinity text, used', ReadToken('-Infinity', 'text', 'used'));
        Observer.Observe('-Infinity text, statement', ReadToken('-Infinity', 'text', 'statement'));
        Observer.Observe('{"a":-Infinity} text, used', ReadToken('{"a":-Infinity}', 'text', 'used'));
        Observer.Observe('{"a":-Infinity} text, statement', ReadToken('{"a":-Infinity}', 'text', 'statement'));
        Observer.Observe('[-Infinity] text, used', ReadToken('[-Infinity]', 'text', 'used'));
        Observer.Observe('[-Infinity] text, statement', ReadToken('[-Infinity]', 'text', 'statement'));
        Observer.Expect('.5 text, used', '0.5');
        Observer.Expect('.5 text, statement', '0.5');
        Observer.Expect('{"a":.5} text, used', '{"a":0.5}');
        Observer.Expect('{"a":.5} text, statement', '{"a":0.5}');
        Observer.Expect('[.5] text, used', '[0.5]');
        Observer.Expect('[.5] text, statement', '[0.5]');
        Observer.Expect('5. text, used', '5.0');
        Observer.Expect('5. text, statement', '5.0');
        Observer.Expect('{"a":5.} text, used', '{"a":5.0}');
        Observer.Expect('{"a":5.} text, statement', '{"a":5.0}');
        Observer.Expect('[5.] text, used', '[5.0]');
        Observer.Expect('[5.] text, statement', '[5.0]');
        Observer.Expect('0x10 text, used', '16');
        Observer.Expect('0x10 text, statement', '16');
        Observer.Expect('{"a":0x10} text, used', '{"a":16}');
        Observer.Expect('{"a":0x10} text, statement', '{"a":16}');
        Observer.Expect('[0x10] text, used', '[16]');
        Observer.Expect('[0x10] text, statement', '[16]');
        Observer.Expect('-Infinity text, used', '"-Infinity"');
        Observer.Expect('-Infinity text, statement', '"-Infinity"');
        Observer.Expect('{"a":-Infinity} text, used', '{"a":"-Infinity"}');
        Observer.Expect('{"a":-Infinity} text, statement', '{"a":"-Infinity"}');
        Observer.Expect('[-Infinity] text, used', '["-Infinity"]');
        Observer.Expect('[-Infinity] text, statement', '["-Infinity"]');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ZeroByte_Text_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('undefined text, used', ReadToken('undefined', 'text', 'used'));
        Observer.Observe('undefined text, statement', ReadToken('undefined', 'text', 'statement'));
        Observer.Observe('{"a":undefined} text, used', ReadToken('{"a":undefined}', 'text', 'used'));
        Observer.Observe('{"a":undefined} text, statement', ReadToken('{"a":undefined}', 'text', 'statement'));
        Observer.Observe('[undefined] text, used', ReadToken('[undefined]', 'text', 'used'));
        Observer.Observe('[undefined] text, statement', ReadToken('[undefined]', 'text', 'statement'));
        Observer.Observe('[,1] text, used', ReadToken('[,1]', 'text', 'used'));
        Observer.Observe('[,1] text, statement', ReadToken('[,1]', 'text', 'statement'));
        Observer.Observe('{,"a":1} text, used', ReadToken('{,"a":1}', 'text', 'used'));
        Observer.Observe('{,"a":1} text, statement', ReadToken('{,"a":1}', 'text', 'statement'));
        Observer.Observe(',1 text, used', ReadToken(',1', 'text', 'used'));
        Observer.Observe(',1 text, statement', ReadToken(',1', 'text', 'statement'));
        Observer.Observe('Infinity text, used', ReadToken('Infinity', 'text', 'used'));
        Observer.Observe('Infinity text, statement', ReadToken('Infinity', 'text', 'statement'));
        Observer.Observe('NaN text, used', ReadToken('NaN', 'text', 'used'));
        Observer.Observe('NaN text, statement', ReadToken('NaN', 'text', 'statement'));
        Observer.Observe('-.5 text, used', ReadToken('-.5', 'text', 'used'));
        Observer.Observe('-.5 text, statement', ReadToken('-.5', 'text', 'statement'));
        Observer.Observe('-5. text, used', ReadToken('-5.', 'text', 'used'));
        Observer.Observe('-5. text, statement', ReadToken('-5.', 'text', 'statement'));
        Observer.Observe('-0x10 text, used', ReadToken('-0x10', 'text', 'used'));
        Observer.Observe('-0x10 text, statement', ReadToken('-0x10', 'text', 'statement'));
        Observer.Observe('+1 text, used', ReadToken('+1', 'text', 'used'));
        Observer.Observe('+1 text, statement', ReadToken('+1', 'text', 'statement'));
        Observer.Expect('undefined text, used', 'undefined');
        Observer.Expect('undefined text, statement', 'undefined');
        Observer.Expect('{"a":undefined} text, used', '{"a":undefined}');
        Observer.Expect('{"a":undefined} text, statement', '{"a":undefined}');
        Observer.Expect('[undefined] text, used', '[undefined]');
        Observer.Expect('[undefined] text, statement', '[undefined]');
        Observer.Expect('[,1] text, used', '[undefined,1]');
        Observer.Expect('[,1] text, statement', '[undefined,1]');
        Observer.Expect('{,"a":1} text, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{,"a":1} text, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect(',1 text, used', 'undefined');
        Observer.Expect(',1 text, statement', 'undefined');
        Observer.Expect('Infinity text, used', '"Infinity"');
        Observer.Expect('Infinity text, statement', '"Infinity"');
        Observer.Expect('NaN text, used', '"NaN"');
        Observer.Expect('NaN text, statement', '"NaN"');
        Observer.Expect('-.5 text, used', '-0.5');
        Observer.Expect('-.5 text, statement', '-0.5');
        Observer.Expect('-5. text, used', '-5.0');
        Observer.Expect('-5. text, statement', '-5.0');
        Observer.Expect('-0x10 text, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('-0x10 text, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('+1 text, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('+1 text, statement', 'error The data does not represent a valid JSON token.');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ZeroByte_Text_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('+Infinity text, used', ReadToken('+Infinity', 'text', 'used'));
        Observer.Observe('+Infinity text, statement', ReadToken('+Infinity', 'text', 'statement'));
        Observer.Expect('+Infinity text, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('+Infinity text, statement', 'error The data does not represent a valid JSON token.');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ZeroByte_Text_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('.5 text, used', ReadValue('.5', 'text', 'used'));
        Observer.Observe('.5 text, statement', ReadValue('.5', 'text', 'statement'));
        Observer.Observe('5. text, used', ReadValue('5.', 'text', 'used'));
        Observer.Observe('5. text, statement', ReadValue('5.', 'text', 'statement'));
        Observer.Observe('0x10 text, used', ReadValue('0x10', 'text', 'used'));
        Observer.Observe('0x10 text, statement', ReadValue('0x10', 'text', 'statement'));
        Observer.Observe('-Infinity text, used', ReadValue('-Infinity', 'text', 'used'));
        Observer.Observe('-Infinity text, statement', ReadValue('-Infinity', 'text', 'statement'));
        Observer.Observe('undefined text, used', ReadValue('undefined', 'text', 'used'));
        Observer.Observe('undefined text, statement', ReadValue('undefined', 'text', 'statement'));
        Observer.Observe(',1 text, used', ReadValue(',1', 'text', 'used'));
        Observer.Observe(',1 text, statement', ReadValue(',1', 'text', 'statement'));
        Observer.Observe('1. text, used', ReadValue('1.', 'text', 'used'));
        Observer.Observe('1. text, statement', ReadValue('1.', 'text', 'statement'));
        Observer.Observe('Infinity text, used', ReadValue('Infinity', 'text', 'used'));
        Observer.Observe('Infinity text, statement', ReadValue('Infinity', 'text', 'statement'));
        Observer.Observe('NaN text, used', ReadValue('NaN', 'text', 'used'));
        Observer.Observe('NaN text, statement', ReadValue('NaN', 'text', 'statement'));
        Observer.Observe('-.5 text, used', ReadValue('-.5', 'text', 'used'));
        Observer.Observe('-.5 text, statement', ReadValue('-.5', 'text', 'statement'));
        Observer.Observe('-5. text, used', ReadValue('-5.', 'text', 'used'));
        Observer.Observe('-5. text, statement', ReadValue('-5.', 'text', 'statement'));
        Observer.Observe('-0x10 text, used', ReadValue('-0x10', 'text', 'used'));
        Observer.Observe('-0x10 text, statement', ReadValue('-0x10', 'text', 'statement'));
        Observer.Expect('.5 text, used', '0.5');
        Observer.Expect('.5 text, statement', '0.5');
        Observer.Expect('5. text, used', '5.0');
        Observer.Expect('5. text, statement', '5.0');
        Observer.Expect('0x10 text, used', '16');
        Observer.Expect('0x10 text, statement', '16');
        Observer.Expect('-Infinity text, used', '"-Infinity"');
        Observer.Expect('-Infinity text, statement', '"-Infinity"');
        Observer.Expect('undefined text, used', 'undefined');
        Observer.Expect('undefined text, statement', 'undefined');
        Observer.Expect(',1 text, used', 'undefined');
        Observer.Expect(',1 text, statement', 'undefined');
        Observer.Expect('1. text, used', '1.0');
        Observer.Expect('1. text, statement', '1.0');
        Observer.Expect('Infinity text, used', '"Infinity"');
        Observer.Expect('Infinity text, statement', '"Infinity"');
        Observer.Expect('NaN text, used', '"NaN"');
        Observer.Expect('NaN text, statement', '"NaN"');
        Observer.Expect('-.5 text, used', '-0.5');
        Observer.Expect('-.5 text, statement', '-0.5');
        Observer.Expect('-5. text, used', '-5.0');
        Observer.Expect('-5. text, statement', '-5.0');
        Observer.Expect('-0x10 text, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('-0x10 text, statement', 'error The data does not represent a valid JSON token.');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ZeroByte_Text_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('+1 text, used', ReadValue('+1', 'text', 'used'));
        Observer.Observe('+1 text, statement', ReadValue('+1', 'text', 'statement'));
        Observer.Observe('+Infinity text, used', ReadValue('+Infinity', 'text', 'used'));
        Observer.Observe('+Infinity text, statement', ReadValue('+Infinity', 'text', 'statement'));
        Observer.Expect('+1 text, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('+1 text, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('+Infinity text, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('+Infinity text, statement', 'error The data does not represent a valid JSON token.');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ZeroByte_Bytes_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('{a~:1} bytes, used', ReadObject('{a~:1}', 'bytes', 'used'));
        Observer.Observe('{a~:1} bytes, statement', ReadObject('{a~:1}', 'bytes', 'statement'));
        Observer.Observe('{~a:1} bytes, used', ReadObject('{~a:1}', 'bytes', 'used'));
        Observer.Observe('{~a:1} bytes, statement', ReadObject('{~a:1}', 'bytes', 'statement'));
        Observer.Observe('{a~b:1} bytes, used', ReadObject('{a~b:1}', 'bytes', 'used'));
        Observer.Observe('{a~b:1} bytes, statement', ReadObject('{a~b:1}', 'bytes', 'statement'));
        Observer.Observe('{~a~:~1~}~ bytes, used', ReadObject('{~a~:~1~}~', 'bytes', 'used'));
        Observer.Observe('{~a~:~1~}~ bytes, statement', ReadObject('{~a~:~1~}~', 'bytes', 'statement'));
        Observer.Observe('{~a~b~:~1~}~ bytes, used', ReadObject('{~a~b~:~1~}~', 'bytes', 'used'));
        Observer.Observe('{~a~b~:~1~}~ bytes, statement', ReadObject('{~a~b~:~1~}~', 'bytes', 'statement'));
        Observer.Observe('{a:1}~ bytes, used', ReadObject('{a:1}~', 'bytes', 'used'));
        Observer.Observe('{a:1}~ bytes, statement', ReadObject('{a:1}~', 'bytes', 'statement'));
        Observer.Observe('{"o":{a~:1}} bytes, used', ReadObject('{"o":{a~:1}}', 'bytes', 'used'));
        Observer.Observe('{"o":{a~:1}} bytes, statement', ReadObject('{"o":{a~:1}}', 'bytes', 'statement'));
        Observer.Observe('{~"~o~"~:~{~a~b~:~1~}~}~ bytes, used', ReadObject('{~"~o~"~:~{~a~b~:~1~}~}~', 'bytes', 'used'));
        Observer.Observe('{~"~o~"~:~{~a~b~:~1~}~}~ bytes, statement', ReadObject('{~"~o~"~:~{~a~b~:~1~}~}~', 'bytes', 'statement'));
        Observer.Observe('{''a'':''x~y''} bytes, used', ReadObject('{''a'':''x~y''}', 'bytes', 'used'));
        Observer.Observe('{''a'':''x~y''} bytes, statement', ReadObject('{''a'':''x~y''}', 'bytes', 'statement'));
        Observer.Observe('{''k~z'':1} bytes, used', ReadObject('{''k~z'':1}', 'bytes', 'used'));
        Observer.Observe('{''k~z'':1} bytes, statement', ReadObject('{''k~z'':1}', 'bytes', 'statement'));
        Observer.Observe('{~''~a~''~:~''~b~''~}~ bytes, used', ReadObject('{~''~a~''~:~''~b~''~}~', 'bytes', 'used'));
        Observer.Observe('{~''~a~''~:~''~b~''~}~ bytes, statement', ReadObject('{~''~a~''~:~''~b~''~}~', 'bytes', 'statement'));
        Observer.Observe('{"a":"x^~y"} bytes, used', ReadObject('{"a":"x^~y"}', 'bytes', 'used'));
        Observer.Observe('{"a":"x^~y"} bytes, statement', ReadObject('{"a":"x^~y"}', 'bytes', 'statement'));
        Observer.Expect('{a~:1} bytes, used', '{"a":1}');
        Observer.Expect('{a~:1} bytes, statement', '{"a":1}');
        Observer.Expect('{~a:1} bytes, used', '{"a":1}');
        Observer.Expect('{~a:1} bytes, statement', '{"a":1}');
        Observer.Expect('{a~b:1} bytes, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{a~b:1} bytes, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('{~a~:~1~}~ bytes, used', '{"a":1}');
        Observer.Expect('{~a~:~1~}~ bytes, statement', '{"a":1}');
        Observer.Expect('{~a~b~:~1~}~ bytes, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{~a~b~:~1~}~ bytes, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('{a:1}~ bytes, used', '{"a":1}');
        Observer.Expect('{a:1}~ bytes, statement', '{"a":1}');
        Observer.Expect('{"o":{a~:1}} bytes, used', '{"o":{"a":1}}');
        Observer.Expect('{"o":{a~:1}} bytes, statement', '{"o":{"a":1}}');
        Observer.Expect('{~"~o~"~:~{~a~b~:~1~}~}~ bytes, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{~"~o~"~:~{~a~b~:~1~}~}~ bytes, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('{''a'':''x~y''} bytes, used', '{"a":"x\u0000y"}');
        Observer.Expect('{''a'':''x~y''} bytes, statement', '{"a":"x\u0000y"}');
        Observer.Expect('{''k~z'':1} bytes, used', '{"k\u0000z":1}');
        Observer.Expect('{''k~z'':1} bytes, statement', '{"k\u0000z":1}');
        Observer.Expect('{~''~a~''~:~''~b~''~}~ bytes, used', '{"\u0000a\u0000":"\u0000b\u0000"}');
        Observer.Expect('{~''~a~''~:~''~b~''~}~ bytes, statement', '{"\u0000a\u0000":"\u0000b\u0000"}');
        Observer.Expect('{"a":"x^~y"} bytes, used', '{"a":"x\n\u0000y"}');
        Observer.Expect('{"a":"x^~y"} bytes, statement', '{"a":"x\n\u0000y"}');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ZeroByte_Bytes_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('{"o":{"a":"x^~y"}} bytes, used', ReadObject('{"o":{"a":"x^~y"}}', 'bytes', 'used'));
        Observer.Observe('{"o":{"a":"x^~y"}} bytes, statement', ReadObject('{"o":{"a":"x^~y"}}', 'bytes', 'statement'));
        Observer.Observe('{"k^~z":1} bytes, used', ReadObject('{"k^~z":1}', 'bytes', 'used'));
        Observer.Observe('{"k^~z":1} bytes, statement', ReadObject('{"k^~z":1}', 'bytes', 'statement'));
        Observer.Observe('{''a'':''x^~y''} bytes, used', ReadObject('{''a'':''x^~y''}', 'bytes', 'used'));
        Observer.Observe('{''a'':''x^~y''} bytes, statement', ReadObject('{''a'':''x^~y''}', 'bytes', 'statement'));
        Observer.Observe('{"a":"x^y"}~ bytes, used', ReadObject('{"a":"x^y"}~', 'bytes', 'used'));
        Observer.Observe('{"a":"x^y"}~ bytes, statement', ReadObject('{"a":"x^y"}~', 'bytes', 'statement'));
        Observer.Observe('{"a":"x|~y"} bytes, used', ReadObject('{"a":"x|~y"}', 'bytes', 'used'));
        Observer.Observe('{"a":"x|~y"} bytes, statement', ReadObject('{"a":"x|~y"}', 'bytes', 'statement'));
        Observer.Observe('{"o":{"a":"x|~y"}} bytes, used', ReadObject('{"o":{"a":"x|~y"}}', 'bytes', 'used'));
        Observer.Observe('{"o":{"a":"x|~y"}} bytes, statement', ReadObject('{"o":{"a":"x|~y"}}', 'bytes', 'statement'));
        Observer.Observe('{"k|~z":1} bytes, used', ReadObject('{"k|~z":1}', 'bytes', 'used'));
        Observer.Observe('{"k|~z":1} bytes, statement', ReadObject('{"k|~z":1}', 'bytes', 'statement'));
        Observer.Observe('{''a'':''x|~y''} bytes, used', ReadObject('{''a'':''x|~y''}', 'bytes', 'used'));
        Observer.Observe('{''a'':''x|~y''} bytes, statement', ReadObject('{''a'':''x|~y''}', 'bytes', 'statement'));
        Observer.Observe('{"a":"x|y"}~ bytes, used', ReadObject('{"a":"x|y"}~', 'bytes', 'used'));
        Observer.Observe('{"a":"x|y"}~ bytes, statement', ReadObject('{"a":"x|y"}~', 'bytes', 'statement'));
        Observer.Observe('{"a":"x&~y"} bytes, used', ReadObject('{"a":"x&~y"}', 'bytes', 'used'));
        Observer.Observe('{"a":"x&~y"} bytes, statement', ReadObject('{"a":"x&~y"}', 'bytes', 'statement'));
        Observer.Observe('{"o":{"a":"x&~y"}} bytes, used', ReadObject('{"o":{"a":"x&~y"}}', 'bytes', 'used'));
        Observer.Observe('{"o":{"a":"x&~y"}} bytes, statement', ReadObject('{"o":{"a":"x&~y"}}', 'bytes', 'statement'));
        Observer.Observe('{"k&~z":1} bytes, used', ReadObject('{"k&~z":1}', 'bytes', 'used'));
        Observer.Observe('{"k&~z":1} bytes, statement', ReadObject('{"k&~z":1}', 'bytes', 'statement'));
        Observer.Expect('{"o":{"a":"x^~y"}} bytes, used', '{"o":{"a":"x\n\u0000y"}}');
        Observer.Expect('{"o":{"a":"x^~y"}} bytes, statement', '{"o":{"a":"x\n\u0000y"}}');
        Observer.Expect('{"k^~z":1} bytes, used', '{"k\n\u0000z":1}');
        Observer.Expect('{"k^~z":1} bytes, statement', '{"k\n\u0000z":1}');
        Observer.Expect('{''a'':''x^~y''} bytes, used', '{"a":"x\n\u0000y"}');
        Observer.Expect('{''a'':''x^~y''} bytes, statement', '{"a":"x\n\u0000y"}');
        Observer.Expect('{"a":"x^y"}~ bytes, used', '{"a":"x\ny"}');
        Observer.Expect('{"a":"x^y"}~ bytes, statement', '{"a":"x\ny"}');
        Observer.Expect('{"a":"x|~y"} bytes, used', '{"a":"x\t\u0000y"}');
        Observer.Expect('{"a":"x|~y"} bytes, statement', '{"a":"x\t\u0000y"}');
        Observer.Expect('{"o":{"a":"x|~y"}} bytes, used', '{"o":{"a":"x\t\u0000y"}}');
        Observer.Expect('{"o":{"a":"x|~y"}} bytes, statement', '{"o":{"a":"x\t\u0000y"}}');
        Observer.Expect('{"k|~z":1} bytes, used', '{"k\t\u0000z":1}');
        Observer.Expect('{"k|~z":1} bytes, statement', '{"k\t\u0000z":1}');
        Observer.Expect('{''a'':''x|~y''} bytes, used', '{"a":"x\t\u0000y"}');
        Observer.Expect('{''a'':''x|~y''} bytes, statement', '{"a":"x\t\u0000y"}');
        Observer.Expect('{"a":"x|y"}~ bytes, used', '{"a":"x\ty"}');
        Observer.Expect('{"a":"x|y"}~ bytes, statement', '{"a":"x\ty"}');
        Observer.Expect('{"a":"x&~y"} bytes, used', '{"a":"x\u0001\u0000y"}');
        Observer.Expect('{"a":"x&~y"} bytes, statement', '{"a":"x\u0001\u0000y"}');
        Observer.Expect('{"o":{"a":"x&~y"}} bytes, used', '{"o":{"a":"x\u0001\u0000y"}}');
        Observer.Expect('{"o":{"a":"x&~y"}} bytes, statement', '{"o":{"a":"x\u0001\u0000y"}}');
        Observer.Expect('{"k&~z":1} bytes, used', '{"k\u0001\u0000z":1}');
        Observer.Expect('{"k&~z":1} bytes, statement', '{"k\u0001\u0000z":1}');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ZeroByte_Bytes_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('{''a'':''x&~y''} bytes, used', ReadObject('{''a'':''x&~y''}', 'bytes', 'used'));
        Observer.Observe('{''a'':''x&~y''} bytes, statement', ReadObject('{''a'':''x&~y''}', 'bytes', 'statement'));
        Observer.Observe('{"a":"x&y"}~ bytes, used', ReadObject('{"a":"x&y"}~', 'bytes', 'used'));
        Observer.Observe('{"a":"x&y"}~ bytes, statement', ReadObject('{"a":"x&y"}~', 'bytes', 'statement'));
        Observer.Observe('{"a":"x`~y"} bytes, used', ReadObject('{"a":"x`~y"}', 'bytes', 'used'));
        Observer.Observe('{"a":"x`~y"} bytes, statement', ReadObject('{"a":"x`~y"}', 'bytes', 'statement'));
        Observer.Observe('{"o":{"a":"x`~y"}} bytes, used', ReadObject('{"o":{"a":"x`~y"}}', 'bytes', 'used'));
        Observer.Observe('{"o":{"a":"x`~y"}} bytes, statement', ReadObject('{"o":{"a":"x`~y"}}', 'bytes', 'statement'));
        Observer.Observe('{"k`~z":1} bytes, used', ReadObject('{"k`~z":1}', 'bytes', 'used'));
        Observer.Observe('{"k`~z":1} bytes, statement', ReadObject('{"k`~z":1}', 'bytes', 'statement'));
        Observer.Observe('{''a'':''x`~y''} bytes, used', ReadObject('{''a'':''x`~y''}', 'bytes', 'used'));
        Observer.Observe('{''a'':''x`~y''} bytes, statement', ReadObject('{''a'':''x`~y''}', 'bytes', 'statement'));
        Observer.Observe('{"a":"x`y"}~ bytes, used', ReadObject('{"a":"x`y"}~', 'bytes', 'used'));
        Observer.Observe('{"a":"x`y"}~ bytes, statement', ReadObject('{"a":"x`y"}~', 'bytes', 'statement'));
        Observer.Expect('{''a'':''x&~y''} bytes, used', '{"a":"x\u0001\u0000y"}');
        Observer.Expect('{''a'':''x&~y''} bytes, statement', '{"a":"x\u0001\u0000y"}');
        Observer.Expect('{"a":"x&y"}~ bytes, used', '{"a":"x\u0001y"}');
        Observer.Expect('{"a":"x&y"}~ bytes, statement', '{"a":"x\u0001y"}');
        Observer.Expect('{"a":"x`~y"} bytes, used', '{"a":"x\u001f\u0000y"}');
        Observer.Expect('{"a":"x`~y"} bytes, statement', '{"a":"x\u001f\u0000y"}');
        Observer.Expect('{"o":{"a":"x`~y"}} bytes, used', '{"o":{"a":"x\u001f\u0000y"}}');
        Observer.Expect('{"o":{"a":"x`~y"}} bytes, statement', '{"o":{"a":"x\u001f\u0000y"}}');
        Observer.Expect('{"k`~z":1} bytes, used', '{"k\u001f\u0000z":1}');
        Observer.Expect('{"k`~z":1} bytes, statement', '{"k\u001f\u0000z":1}');
        Observer.Expect('{''a'':''x`~y''} bytes, used', '{"a":"x\u001f\u0000y"}');
        Observer.Expect('{''a'':''x`~y''} bytes, statement', '{"a":"x\u001f\u0000y"}');
        Observer.Expect('{"a":"x`y"}~ bytes, used', '{"a":"x\u001fy"}');
        Observer.Expect('{"a":"x`y"}~ bytes, statement', '{"a":"x\u001fy"}');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ZeroByte_Bytes_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('{a~:1} bytes, used', ReadToken('{a~:1}', 'bytes', 'used'));
        Observer.Observe('{a~:1} bytes, statement', ReadToken('{a~:1}', 'bytes', 'statement'));
        Observer.Observe('{~a:1} bytes, used', ReadToken('{~a:1}', 'bytes', 'used'));
        Observer.Observe('{~a:1} bytes, statement', ReadToken('{~a:1}', 'bytes', 'statement'));
        Observer.Observe('{a~b:1} bytes, used', ReadToken('{a~b:1}', 'bytes', 'used'));
        Observer.Observe('{a~b:1} bytes, statement', ReadToken('{a~b:1}', 'bytes', 'statement'));
        Observer.Observe('{~a~:~1~}~ bytes, used', ReadToken('{~a~:~1~}~', 'bytes', 'used'));
        Observer.Observe('{~a~:~1~}~ bytes, statement', ReadToken('{~a~:~1~}~', 'bytes', 'statement'));
        Observer.Observe('{~a~b~:~1~}~ bytes, used', ReadToken('{~a~b~:~1~}~', 'bytes', 'used'));
        Observer.Observe('{~a~b~:~1~}~ bytes, statement', ReadToken('{~a~b~:~1~}~', 'bytes', 'statement'));
        Observer.Observe('{a:1}~ bytes, used', ReadToken('{a:1}~', 'bytes', 'used'));
        Observer.Observe('{a:1}~ bytes, statement', ReadToken('{a:1}~', 'bytes', 'statement'));
        Observer.Observe('{"o":{a~:1}} bytes, used', ReadToken('{"o":{a~:1}}', 'bytes', 'used'));
        Observer.Observe('{"o":{a~:1}} bytes, statement', ReadToken('{"o":{a~:1}}', 'bytes', 'statement'));
        Observer.Observe('{~"~o~"~:~{~a~b~:~1~}~}~ bytes, used', ReadToken('{~"~o~"~:~{~a~b~:~1~}~}~', 'bytes', 'used'));
        Observer.Observe('{~"~o~"~:~{~a~b~:~1~}~}~ bytes, statement', ReadToken('{~"~o~"~:~{~a~b~:~1~}~}~', 'bytes', 'statement'));
        Observer.Observe('{''a'':''x~y''} bytes, used', ReadToken('{''a'':''x~y''}', 'bytes', 'used'));
        Observer.Observe('{''a'':''x~y''} bytes, statement', ReadToken('{''a'':''x~y''}', 'bytes', 'statement'));
        Observer.Observe('''x~y'' bytes, used', ReadToken('''x~y''', 'bytes', 'used'));
        Observer.Observe('''x~y'' bytes, statement', ReadToken('''x~y''', 'bytes', 'statement'));
        Observer.Observe('[~''~a~''~]~ bytes, used', ReadToken('[~''~a~''~]~', 'bytes', 'used'));
        Observer.Observe('[~''~a~''~]~ bytes, statement', ReadToken('[~''~a~''~]~', 'bytes', 'statement'));
        Observer.Observe('''~a~''~ bytes, used', ReadToken('''~a~''~', 'bytes', 'used'));
        Observer.Observe('''~a~''~ bytes, statement', ReadToken('''~a~''~', 'bytes', 'statement'));
        Observer.Expect('{a~:1} bytes, used', '{"a":1}');
        Observer.Expect('{a~:1} bytes, statement', '{"a":1}');
        Observer.Expect('{~a:1} bytes, used', '{"a":1}');
        Observer.Expect('{~a:1} bytes, statement', '{"a":1}');
        Observer.Expect('{a~b:1} bytes, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{a~b:1} bytes, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('{~a~:~1~}~ bytes, used', '{"a":1}');
        Observer.Expect('{~a~:~1~}~ bytes, statement', '{"a":1}');
        Observer.Expect('{~a~b~:~1~}~ bytes, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{~a~b~:~1~}~ bytes, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('{a:1}~ bytes, used', '{"a":1}');
        Observer.Expect('{a:1}~ bytes, statement', '{"a":1}');
        Observer.Expect('{"o":{a~:1}} bytes, used', '{"o":{"a":1}}');
        Observer.Expect('{"o":{a~:1}} bytes, statement', '{"o":{"a":1}}');
        Observer.Expect('{~"~o~"~:~{~a~b~:~1~}~}~ bytes, used', 'false The data does not represent a valid JSON token.');
        Observer.Expect('{~"~o~"~:~{~a~b~:~1~}~}~ bytes, statement', 'error The data does not represent a valid JSON token.');
        Observer.Expect('{''a'':''x~y''} bytes, used', '{"a":"x\u0000y"}');
        Observer.Expect('{''a'':''x~y''} bytes, statement', '{"a":"x\u0000y"}');
        Observer.Expect('''x~y'' bytes, used', '"x\u0000y"');
        Observer.Expect('''x~y'' bytes, statement', '"x\u0000y"');
        Observer.Expect('[~''~a~''~]~ bytes, used', '["\u0000a\u0000"]');
        Observer.Expect('[~''~a~''~]~ bytes, statement', '["\u0000a\u0000"]');
        Observer.Expect('''~a~''~ bytes, used', '"\u0000a\u0000"');
        Observer.Expect('''~a~''~ bytes, statement', '"\u0000a\u0000"');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ZeroByte_Bytes_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('{"a":"x~^y"} bytes, used', ReadToken('{"a":"x~^y"}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~^y"} bytes, statement', ReadToken('{"a":"x~^y"}', 'bytes', 'statement'));
        Observer.Observe('{"a":"x~|y"} bytes, used', ReadToken('{"a":"x~|y"}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~|y"} bytes, statement', ReadToken('{"a":"x~|y"}', 'bytes', 'statement'));
        Observer.Observe('{"a":"x~&y"} bytes, used', ReadToken('{"a":"x~&y"}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~&y"} bytes, statement', ReadToken('{"a":"x~&y"}', 'bytes', 'statement'));
        Observer.Observe('{"a":"x~`y"} bytes, used', ReadToken('{"a":"x~`y"}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~`y"} bytes, statement', ReadToken('{"a":"x~`y"}', 'bytes', 'statement'));
        Observer.Expect('{"a":"x~^y"} bytes, used', '{"a":"x\u0000\ny"}');
        Observer.Expect('{"a":"x~^y"} bytes, statement', '{"a":"x\u0000\ny"}');
        Observer.Expect('{"a":"x~|y"} bytes, used', '{"a":"x\u0000\ty"}');
        Observer.Expect('{"a":"x~|y"} bytes, statement', '{"a":"x\u0000\ty"}');
        Observer.Expect('{"a":"x~&y"} bytes, used', '{"a":"x\u0000\u0001y"}');
        Observer.Expect('{"a":"x~&y"} bytes, statement', '{"a":"x\u0000\u0001y"}');
        Observer.Expect('{"a":"x~`y"} bytes, used', '{"a":"x\u0000\u001fy"}');
        Observer.Expect('{"a":"x~`y"} bytes, statement', '{"a":"x\u0000\u001fy"}');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_ZeroByte_Bytes_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('[''x~y''] bytes, used', ReadArray('[''x~y'']', 'bytes', 'used'));
        Observer.Observe('[''x~y''] bytes, statement', ReadArray('[''x~y'']', 'bytes', 'statement'));
        Observer.Observe('[~''~a~''~]~ bytes, used', ReadArray('[~''~a~''~]~', 'bytes', 'used'));
        Observer.Observe('[~''~a~''~]~ bytes, statement', ReadArray('[~''~a~''~]~', 'bytes', 'statement'));
        Observer.Observe('[''a'']~ bytes, used', ReadArray('[''a'']~', 'bytes', 'used'));
        Observer.Observe('[''a'']~ bytes, statement', ReadArray('[''a'']~', 'bytes', 'statement'));
        Observer.Observe('~[''a''] bytes, used', ReadArray('~[''a'']', 'bytes', 'used'));
        Observer.Observe('~[''a''] bytes, statement', ReadArray('~[''a'']', 'bytes', 'statement'));
        Observer.Observe('["x~y",''a''] bytes, used', ReadArray('["x~y",''a'']', 'bytes', 'used'));
        Observer.Observe('["x~y",''a''] bytes, statement', ReadArray('["x~y",''a'']', 'bytes', 'statement'));
        Observer.Observe('["x^~y"] bytes, used', ReadArray('["x^~y"]', 'bytes', 'used'));
        Observer.Observe('["x^~y"] bytes, statement', ReadArray('["x^~y"]', 'bytes', 'statement'));
        Observer.Observe('["x|~y"] bytes, used', ReadArray('["x|~y"]', 'bytes', 'used'));
        Observer.Observe('["x|~y"] bytes, statement', ReadArray('["x|~y"]', 'bytes', 'statement'));
        Observer.Observe('["x&~y"] bytes, used', ReadArray('["x&~y"]', 'bytes', 'used'));
        Observer.Observe('["x&~y"] bytes, statement', ReadArray('["x&~y"]', 'bytes', 'statement'));
        Observer.Observe('["x`~y"] bytes, used', ReadArray('["x`~y"]', 'bytes', 'used'));
        Observer.Observe('["x`~y"] bytes, statement', ReadArray('["x`~y"]', 'bytes', 'statement'));
        Observer.Expect('[''x~y''] bytes, used', '["x\u0000y"]');
        Observer.Expect('[''x~y''] bytes, statement', '["x\u0000y"]');
        Observer.Expect('[~''~a~''~]~ bytes, used', '["\u0000a\u0000"]');
        Observer.Expect('[~''~a~''~]~ bytes, statement', '["\u0000a\u0000"]');
        Observer.Expect('[''a'']~ bytes, used', '["a"]');
        Observer.Expect('[''a'']~ bytes, statement', '["a"]');
        Observer.Expect('~[''a''] bytes, used', '["a"]');
        Observer.Expect('~[''a''] bytes, statement', '["a"]');
        Observer.Expect('["x~y",''a''] bytes, used', '["x\u0000y","a"]');
        Observer.Expect('["x~y",''a''] bytes, statement', '["x\u0000y","a"]');
        Observer.Expect('["x^~y"] bytes, used', '["x\n\u0000y"]');
        Observer.Expect('["x^~y"] bytes, statement', '["x\n\u0000y"]');
        Observer.Expect('["x|~y"] bytes, used', '["x\t\u0000y"]');
        Observer.Expect('["x|~y"] bytes, statement', '["x\t\u0000y"]');
        Observer.Expect('["x&~y"] bytes, used', '["x\u0001\u0000y"]');
        Observer.Expect('["x&~y"] bytes, statement', '["x\u0001\u0000y"]');
        Observer.Expect('["x`~y"] bytes, used', '["x\u001f\u0000y"]');
        Observer.Expect('["x`~y"] bytes, statement', '["x\u001f\u0000y"]');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ZeroByte_Bytes_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('''x~y'' bytes, used', ReadValue('''x~y''', 'bytes', 'used'));
        Observer.Observe('''x~y'' bytes, statement', ReadValue('''x~y''', 'bytes', 'statement'));
        Observer.Observe('''~a~''~ bytes, used', ReadValue('''~a~''~', 'bytes', 'used'));
        Observer.Observe('''~a~''~ bytes, statement', ReadValue('''~a~''~', 'bytes', 'statement'));
        Observer.Observe('"x^~y" bytes, used', ReadValue('"x^~y"', 'bytes', 'used'));
        Observer.Observe('"x^~y" bytes, statement', ReadValue('"x^~y"', 'bytes', 'statement'));
        Observer.Observe('"x|~y" bytes, used', ReadValue('"x|~y"', 'bytes', 'used'));
        Observer.Observe('"x|~y" bytes, statement', ReadValue('"x|~y"', 'bytes', 'statement'));
        Observer.Observe('"x&~y" bytes, used', ReadValue('"x&~y"', 'bytes', 'used'));
        Observer.Observe('"x&~y" bytes, statement', ReadValue('"x&~y"', 'bytes', 'statement'));
        Observer.Observe('"x`~y" bytes, used', ReadValue('"x`~y"', 'bytes', 'used'));
        Observer.Observe('"x`~y" bytes, statement', ReadValue('"x`~y"', 'bytes', 'statement'));
        Observer.Expect('''x~y'' bytes, used', '"x\u0000y"');
        Observer.Expect('''x~y'' bytes, statement', '"x\u0000y"');
        Observer.Expect('''~a~''~ bytes, used', '"\u0000a\u0000"');
        Observer.Expect('''~a~''~ bytes, statement', '"\u0000a\u0000"');
        Observer.Expect('"x^~y" bytes, used', '"x\n\u0000y"');
        Observer.Expect('"x^~y" bytes, statement', '"x\n\u0000y"');
        Observer.Expect('"x|~y" bytes, used', '"x\t\u0000y"');
        Observer.Expect('"x|~y" bytes, statement', '"x\t\u0000y"');
        Observer.Expect('"x&~y" bytes, used', '"x\u0001\u0000y"');
        Observer.Expect('"x&~y" bytes, statement', '"x\u0001\u0000y"');
        Observer.Expect('"x`~y" bytes, used', '"x\u001f\u0000y"');
        Observer.Expect('"x`~y" bytes, statement', '"x\u001f\u0000y"');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ZeroByte_Text_Constructor_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('{"a":new Date(1)} text, used', ReadObject('{"a":new Date(1)}', 'text', 'used'));
        Observer.Observe('{"a":new Date(1)} text, statement', ReadObject('{"a":new Date(1)}', 'text', 'statement'));
        Observer.Expect('{"a":new Date(1)} text, used', '{"a":new Date(1)}');
        Observer.Expect('{"a":new Date(1)} text, statement', '{"a":new Date(1)}');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_ZeroByte_Text_Constructor_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('[new Date(1)] text, used', ReadArray('[new Date(1)]', 'text', 'used'));
        Observer.Observe('[new Date(1)] text, statement', ReadArray('[new Date(1)]', 'text', 'statement'));
        Observer.Expect('[new Date(1)] text, used', '[new Date(1)]');
        Observer.Expect('[new Date(1)] text, statement', '[new Date(1)]');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ZeroByte_Text_Constructor_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('new Date(1) text, used', ReadToken('new Date(1)', 'text', 'used'));
        Observer.Observe('new Date(1) text, statement', ReadToken('new Date(1)', 'text', 'statement'));
        Observer.Expect('new Date(1) text, used', 'false JSON tokens of type ''Constructor'' are not supported by this implementation.');
        Observer.Expect('new Date(1) text, statement', 'error JSON tokens of type ''Constructor'' are not supported by this implementation.');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ZeroByte_Text_Constructor_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('new Date(1) text, used', ReadValue('new Date(1)', 'text', 'used'));
        Observer.Observe('new Date(1) text, statement', ReadValue('new Date(1)', 'text', 'statement'));
        Observer.Expect('new Date(1) text, used', 'false JSON tokens of type ''Constructor'' are not supported by this implementation.');
        Observer.Expect('new Date(1) text, statement', 'error JSON tokens of type ''Constructor'' are not supported by this implementation.');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ZeroByte_Bytes_ControlCharBesideString_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('{"a":"x~y","b":"u|v"} bytes, used', ReadObject('{"a":"x~y","b":"u|v"}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","o":{"b":"u|v"}} bytes, used', ReadObject('{"a":"x~y","o":{"b":"u|v"}}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","k|z":1} bytes, used', ReadObject('{"a":"x~y","k|z":1}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","o":{"k|z":1}} bytes, used', ReadObject('{"a":"x~y","o":{"k|z":1}}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","b":''u|v''} bytes, used', ReadObject('{"a":"x~y","b":''u|v''}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","o":{"b":''u|v''}} bytes, used', ReadObject('{"a":"x~y","o":{"b":''u|v''}}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y",''k|z'':1} bytes, used', ReadObject('{"a":"x~y",''k|z'':1}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","o":{''k|z'':1}} bytes, used', ReadObject('{"a":"x~y","o":{''k|z'':1}}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","b":"u&v"} bytes, used', ReadObject('{"a":"x~y","b":"u&v"}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","o":{"b":"u&v"}} bytes, used', ReadObject('{"a":"x~y","o":{"b":"u&v"}}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","k&z":1} bytes, used', ReadObject('{"a":"x~y","k&z":1}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","o":{"k&z":1}} bytes, used', ReadObject('{"a":"x~y","o":{"k&z":1}}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","b":''u&v''} bytes, used', ReadObject('{"a":"x~y","b":''u&v''}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","o":{"b":''u&v''}} bytes, used', ReadObject('{"a":"x~y","o":{"b":''u&v''}}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y",''k&z'':1} bytes, used', ReadObject('{"a":"x~y",''k&z'':1}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","o":{''k&z'':1}} bytes, used', ReadObject('{"a":"x~y","o":{''k&z'':1}}', 'bytes', 'used'));
        Observer.Expect('{"a":"x~y","b":"u|v"} bytes, used', '{"a":"x\u0000y","b":"u\tv"}');
        Observer.Expect('{"a":"x~y","o":{"b":"u|v"}} bytes, used', '{"a":"x\u0000y","o":{"b":"u\tv"}}');
        Observer.Expect('{"a":"x~y","k|z":1} bytes, used', '{"a":"x\u0000y","k\tz":1}');
        Observer.Expect('{"a":"x~y","o":{"k|z":1}} bytes, used', '{"a":"x\u0000y","o":{"k\tz":1}}');
        Observer.Expect('{"a":"x~y","b":''u|v''} bytes, used', '{"a":"x\u0000y","b":"u\tv"}');
        Observer.Expect('{"a":"x~y","o":{"b":''u|v''}} bytes, used', '{"a":"x\u0000y","o":{"b":"u\tv"}}');
        Observer.Expect('{"a":"x~y",''k|z'':1} bytes, used', '{"a":"x\u0000y","k\tz":1}');
        Observer.Expect('{"a":"x~y","o":{''k|z'':1}} bytes, used', '{"a":"x\u0000y","o":{"k\tz":1}}');
        Observer.Expect('{"a":"x~y","b":"u&v"} bytes, used', '{"a":"x\u0000y","b":"u\u0001v"}');
        Observer.Expect('{"a":"x~y","o":{"b":"u&v"}} bytes, used', '{"a":"x\u0000y","o":{"b":"u\u0001v"}}');
        Observer.Expect('{"a":"x~y","k&z":1} bytes, used', '{"a":"x\u0000y","k\u0001z":1}');
        Observer.Expect('{"a":"x~y","o":{"k&z":1}} bytes, used', '{"a":"x\u0000y","o":{"k\u0001z":1}}');
        Observer.Expect('{"a":"x~y","b":''u&v''} bytes, used', '{"a":"x\u0000y","b":"u\u0001v"}');
        Observer.Expect('{"a":"x~y","o":{"b":''u&v''}} bytes, used', '{"a":"x\u0000y","o":{"b":"u\u0001v"}}');
        Observer.Expect('{"a":"x~y",''k&z'':1} bytes, used', '{"a":"x\u0000y","k\u0001z":1}');
        Observer.Expect('{"a":"x~y","o":{''k&z'':1}} bytes, used', '{"a":"x\u0000y","o":{"k\u0001z":1}}');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ZeroByte_Bytes_ControlCharBesideString_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('{"a":"x~y","b":"u|v"} bytes, used', ReadToken('{"a":"x~y","b":"u|v"}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","o":{"b":"u|v"}} bytes, used', ReadToken('{"a":"x~y","o":{"b":"u|v"}}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","k|z":1} bytes, used', ReadToken('{"a":"x~y","k|z":1}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","o":{"k|z":1}} bytes, used', ReadToken('{"a":"x~y","o":{"k|z":1}}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","b":''u|v''} bytes, used', ReadToken('{"a":"x~y","b":''u|v''}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","o":{"b":''u|v''}} bytes, used', ReadToken('{"a":"x~y","o":{"b":''u|v''}}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y",''k|z'':1} bytes, used', ReadToken('{"a":"x~y",''k|z'':1}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","o":{''k|z'':1}} bytes, used', ReadToken('{"a":"x~y","o":{''k|z'':1}}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","b":"u&v"} bytes, used', ReadToken('{"a":"x~y","b":"u&v"}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","o":{"b":"u&v"}} bytes, used', ReadToken('{"a":"x~y","o":{"b":"u&v"}}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","k&z":1} bytes, used', ReadToken('{"a":"x~y","k&z":1}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","o":{"k&z":1}} bytes, used', ReadToken('{"a":"x~y","o":{"k&z":1}}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","b":''u&v''} bytes, used', ReadToken('{"a":"x~y","b":''u&v''}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","o":{"b":''u&v''}} bytes, used', ReadToken('{"a":"x~y","o":{"b":''u&v''}}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y",''k&z'':1} bytes, used', ReadToken('{"a":"x~y",''k&z'':1}', 'bytes', 'used'));
        Observer.Observe('{"a":"x~y","o":{''k&z'':1}} bytes, used', ReadToken('{"a":"x~y","o":{''k&z'':1}}', 'bytes', 'used'));
        Observer.Expect('{"a":"x~y","b":"u|v"} bytes, used', '{"a":"x\u0000y","b":"u\tv"}');
        Observer.Expect('{"a":"x~y","o":{"b":"u|v"}} bytes, used', '{"a":"x\u0000y","o":{"b":"u\tv"}}');
        Observer.Expect('{"a":"x~y","k|z":1} bytes, used', '{"a":"x\u0000y","k\tz":1}');
        Observer.Expect('{"a":"x~y","o":{"k|z":1}} bytes, used', '{"a":"x\u0000y","o":{"k\tz":1}}');
        Observer.Expect('{"a":"x~y","b":''u|v''} bytes, used', '{"a":"x\u0000y","b":"u\tv"}');
        Observer.Expect('{"a":"x~y","o":{"b":''u|v''}} bytes, used', '{"a":"x\u0000y","o":{"b":"u\tv"}}');
        Observer.Expect('{"a":"x~y",''k|z'':1} bytes, used', '{"a":"x\u0000y","k\tz":1}');
        Observer.Expect('{"a":"x~y","o":{''k|z'':1}} bytes, used', '{"a":"x\u0000y","o":{"k\tz":1}}');
        Observer.Expect('{"a":"x~y","b":"u&v"} bytes, used', '{"a":"x\u0000y","b":"u\u0001v"}');
        Observer.Expect('{"a":"x~y","o":{"b":"u&v"}} bytes, used', '{"a":"x\u0000y","o":{"b":"u\u0001v"}}');
        Observer.Expect('{"a":"x~y","k&z":1} bytes, used', '{"a":"x\u0000y","k\u0001z":1}');
        Observer.Expect('{"a":"x~y","o":{"k&z":1}} bytes, used', '{"a":"x\u0000y","o":{"k\u0001z":1}}');
        Observer.Expect('{"a":"x~y","b":''u&v''} bytes, used', '{"a":"x\u0000y","b":"u\u0001v"}');
        Observer.Expect('{"a":"x~y","o":{"b":''u&v''}} bytes, used', '{"a":"x\u0000y","o":{"b":"u\u0001v"}}');
        Observer.Expect('{"a":"x~y",''k&z'':1} bytes, used', '{"a":"x\u0000y","k\u0001z":1}');
        Observer.Expect('{"a":"x~y","o":{''k&z'':1}} bytes, used', '{"a":"x\u0000y","o":{"k\u0001z":1}}');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_ZeroByte_Bytes_ControlCharBesideString_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('["x~y","u|v"] bytes, used', ReadArray('["x~y","u|v"]', 'bytes', 'used'));
        Observer.Observe('["x~y",["u|v"]] bytes, used', ReadArray('["x~y",["u|v"]]', 'bytes', 'used'));
        Observer.Observe('["x~y",{"k|z":1}] bytes, used', ReadArray('["x~y",{"k|z":1}]', 'bytes', 'used'));
        Observer.Observe('["x~y",''u|v''] bytes, used', ReadArray('["x~y",''u|v'']', 'bytes', 'used'));
        Observer.Observe('["x~y",[''u|v'']] bytes, used', ReadArray('["x~y",[''u|v'']]', 'bytes', 'used'));
        Observer.Observe('["x~y",{''k|z'':1}] bytes, used', ReadArray('["x~y",{''k|z'':1}]', 'bytes', 'used'));
        Observer.Observe('["x~y","u&v"] bytes, used', ReadArray('["x~y","u&v"]', 'bytes', 'used'));
        Observer.Observe('["x~y",["u&v"]] bytes, used', ReadArray('["x~y",["u&v"]]', 'bytes', 'used'));
        Observer.Observe('["x~y",{"k&z":1}] bytes, used', ReadArray('["x~y",{"k&z":1}]', 'bytes', 'used'));
        Observer.Observe('["x~y",''u&v''] bytes, used', ReadArray('["x~y",''u&v'']', 'bytes', 'used'));
        Observer.Observe('["x~y",[''u&v'']] bytes, used', ReadArray('["x~y",[''u&v'']]', 'bytes', 'used'));
        Observer.Observe('["x~y",{''k&z'':1}] bytes, used', ReadArray('["x~y",{''k&z'':1}]', 'bytes', 'used'));
        Observer.Expect('["x~y","u|v"] bytes, used', '["x\u0000y","u\tv"]');
        Observer.Expect('["x~y",["u|v"]] bytes, used', '["x\u0000y",["u\tv"]]');
        Observer.Expect('["x~y",{"k|z":1}] bytes, used', '["x\u0000y",{"k\tz":1}]');
        Observer.Expect('["x~y",''u|v''] bytes, used', '["x\u0000y","u\tv"]');
        Observer.Expect('["x~y",[''u|v'']] bytes, used', '["x\u0000y",["u\tv"]]');
        Observer.Expect('["x~y",{''k|z'':1}] bytes, used', '["x\u0000y",{"k\tz":1}]');
        Observer.Expect('["x~y","u&v"] bytes, used', '["x\u0000y","u\u0001v"]');
        Observer.Expect('["x~y",["u&v"]] bytes, used', '["x\u0000y",["u\u0001v"]]');
        Observer.Expect('["x~y",{"k&z":1}] bytes, used', '["x\u0000y",{"k\u0001z":1}]');
        Observer.Expect('["x~y",''u&v''] bytes, used', '["x\u0000y","u\u0001v"]');
        Observer.Expect('["x~y",[''u&v'']] bytes, used', '["x\u0000y",["u\u0001v"]]');
        Observer.Expect('["x~y",{''k&z'':1}] bytes, used', '["x\u0000y",{"k\u0001z":1}]');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ZeroByte_Bytes_ControlCharInRootString_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('"u|v"~ bytes, used', ReadValue('"u|v"~', 'bytes', 'used'));
        Observer.Observe('''u|v''~ bytes, used', ReadValue('''u|v''~', 'bytes', 'used'));
        Observer.Observe('"u&v"~ bytes, used', ReadValue('"u&v"~', 'bytes', 'used'));
        Observer.Observe('''u&v''~ bytes, used', ReadValue('''u&v''~', 'bytes', 'used'));
        Observer.Expect('"u|v"~ bytes, used', '"u\tv"');
        Observer.Expect('''u|v''~ bytes, used', '"u\tv"');
        Observer.Expect('"u&v"~ bytes, used', '"u\u0001v"');
        Observer.Expect('''u&v''~ bytes, used', '"u\u0001v"');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ZeroByte_Bytes_ControlCharInRootString_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('"u|v"~ bytes, used', ReadToken('"u|v"~', 'bytes', 'used'));
        Observer.Observe('''u|v''~ bytes, used', ReadToken('''u|v''~', 'bytes', 'used'));
        Observer.Observe('"u&v"~ bytes, used', ReadToken('"u&v"~', 'bytes', 'used'));
        Observer.Observe('''u&v''~ bytes, used', ReadToken('''u&v''~', 'bytes', 'used'));
        Observer.Expect('"u|v"~ bytes, used', '"u\tv"');
        Observer.Expect('''u|v''~ bytes, used', '"u\tv"');
        Observer.Expect('"u&v"~ bytes, used', '"u\u0001v"');
        Observer.Expect('''u&v''~ bytes, used', '"u\u0001v"');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ZeroByte_Bytes_UndefinedRoot_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe(',1~ bytes, used', ReadObject(',1~', 'bytes', 'used'));
        Observer.Observe(',1~ bytes, statement', ReadObject(',1~', 'bytes', 'statement'));
        Observer.Observe('~,1 bytes, used', ReadObject('~,1', 'bytes', 'used'));
        Observer.Observe('~,1 bytes, statement', ReadObject('~,1', 'bytes', 'statement'));
        Observer.Observe('undefined~ bytes, used', ReadObject('undefined~', 'bytes', 'used'));
        Observer.Observe('undefined~ bytes, statement', ReadObject('undefined~', 'bytes', 'statement'));
        Observer.Observe('~undefined bytes, used', ReadObject('~undefined', 'bytes', 'used'));
        Observer.Observe('~undefined bytes, statement', ReadObject('~undefined', 'bytes', 'statement'));
        Observer.Expect(',1~ bytes, used', 'false JSON tokens of type ''Undefined'' are not supported by this implementation.');
        Observer.Expect(',1~ bytes, statement', 'error JSON tokens of type ''Undefined'' are not supported by this implementation.');
        Observer.Expect('~,1 bytes, used', 'false JSON tokens of type ''Undefined'' are not supported by this implementation.');
        Observer.Expect('~,1 bytes, statement', 'error JSON tokens of type ''Undefined'' are not supported by this implementation.');
        Observer.Expect('undefined~ bytes, used', 'false JSON tokens of type ''Undefined'' are not supported by this implementation.');
        Observer.Expect('undefined~ bytes, statement', 'error JSON tokens of type ''Undefined'' are not supported by this implementation.');
        Observer.Expect('~undefined bytes, used', 'false JSON tokens of type ''Undefined'' are not supported by this implementation.');
        Observer.Expect('~undefined bytes, statement', 'error JSON tokens of type ''Undefined'' are not supported by this implementation.');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_ZeroByte_Bytes_UndefinedRoot_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe(',1~ bytes, used', ReadArray(',1~', 'bytes', 'used'));
        Observer.Observe(',1~ bytes, statement', ReadArray(',1~', 'bytes', 'statement'));
        Observer.Observe('~,1 bytes, used', ReadArray('~,1', 'bytes', 'used'));
        Observer.Observe('~,1 bytes, statement', ReadArray('~,1', 'bytes', 'statement'));
        Observer.Observe('undefined~ bytes, used', ReadArray('undefined~', 'bytes', 'used'));
        Observer.Observe('undefined~ bytes, statement', ReadArray('undefined~', 'bytes', 'statement'));
        Observer.Observe('~undefined bytes, used', ReadArray('~undefined', 'bytes', 'used'));
        Observer.Observe('~undefined bytes, statement', ReadArray('~undefined', 'bytes', 'statement'));
        Observer.Expect(',1~ bytes, used', 'false JSON tokens of type ''Undefined'' are not supported by this implementation.');
        Observer.Expect(',1~ bytes, statement', 'error JSON tokens of type ''Undefined'' are not supported by this implementation.');
        Observer.Expect('~,1 bytes, used', 'false JSON tokens of type ''Undefined'' are not supported by this implementation.');
        Observer.Expect('~,1 bytes, statement', 'error JSON tokens of type ''Undefined'' are not supported by this implementation.');
        Observer.Expect('undefined~ bytes, used', 'false JSON tokens of type ''Undefined'' are not supported by this implementation.');
        Observer.Expect('undefined~ bytes, statement', 'error JSON tokens of type ''Undefined'' are not supported by this implementation.');
        Observer.Expect('~undefined bytes, used', 'false JSON tokens of type ''Undefined'' are not supported by this implementation.');
        Observer.Expect('~undefined bytes, statement', 'error JSON tokens of type ''Undefined'' are not supported by this implementation.');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ZeroByte_Bytes_LeadingComma_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe(',1~ bytes, used', ReadToken(',1~', 'bytes', 'used'));
        Observer.Observe(',1~ bytes, statement', ReadToken(',1~', 'bytes', 'statement'));
        Observer.Observe('~,1 bytes, used', ReadToken('~,1', 'bytes', 'used'));
        Observer.Observe('~,1 bytes, statement', ReadToken('~,1', 'bytes', 'statement'));
        Observer.Expect(',1~ bytes, used', 'undefined');
        Observer.Expect(',1~ bytes, statement', 'undefined');
        Observer.Expect('~,1 bytes, used', 'undefined');
        Observer.Expect('~,1 bytes, statement', 'undefined');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ZeroByte_Bytes_LeadingComma_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe(',1~ bytes, used', ReadValue(',1~', 'bytes', 'used'));
        Observer.Observe(',1~ bytes, statement', ReadValue(',1~', 'bytes', 'statement'));
        Observer.Observe('~,1 bytes, used', ReadValue('~,1', 'bytes', 'used'));
        Observer.Observe('~,1 bytes, statement', ReadValue('~,1', 'bytes', 'statement'));
        Observer.Expect(',1~ bytes, used', 'undefined');
        Observer.Expect(',1~ bytes, statement', 'undefined');
        Observer.Expect('~,1 bytes, used', 'undefined');
        Observer.Expect('~,1 bytes, statement', 'undefined');
        Observer.Verify();
    end;
}
