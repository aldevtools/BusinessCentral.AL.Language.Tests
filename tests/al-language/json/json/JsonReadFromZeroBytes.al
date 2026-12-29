// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonobject/jsonobject-readfrom-instream-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Blob (60008), Temp Blob (System Application)
// Probe (aldevtools/BusinessCentral.AL.Runner#10597): ReadFrom(InStream) of JsonObject, JsonToken, JsonArray and JsonValue when the stream holds
//   one-byte text with a zero byte outside a string. OutStream.Write(Text) writes such text: it puts one zero byte after the characters.
//   Areas: a document written with OutStream.Write(Text) for each type, stream encoding and use of the answer, with a control without the zero byte;
//   a zero byte written before, between, inside and after the tokens; a single value and a zero byte; a Blob field assigned from another record.
//   The result line is 'ret=<the answer> json=<WriteTo of what was read> eos=<EOS after it>', 'ret=No', or 'error <text>/<code>'.
// Result (77 of the tests measured on 27.5, 28.5 and 29.0, the same on all three): a zero byte between two tokens and after the document is
//   skipped; it ends a number; inside true or a number it makes the document invalid. OutStream.Write(Text, Length) on a UTF-8 stream does not
//   cut the text: 11 characters with Length 7 give 12 bytes. On a stream with the default encoding it does (TestProbeStreamContracts.al, write_text_len3).
//   Still predicted: what ReadFrom answers in the two OutStreamWriteLength tests, and the 8 bytes on the MS-DOS stream.
// Already pinned elsewhere: a zero byte inside a string (JsonReadFromControlChars.al); text after the document (JsonReadFromStreamTokens.al);
//   UTF-16 bytes, where every second byte is 0 (aldevtools/BusinessCentral.AL.Language.Tests#2680).
// Not measured: OutStream.Write(Text, Length) on a Windows or UTF-16 stream, ReadFrom(Text) with a zero character (a Text cannot hold it, JsonReadFromControlChars.al), ReadFromYaml, XmlDocument.ReadFrom.
// BC versions: 27, 28, 29

codeunit 80241 "JSON ReadFrom ZeroByte Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";

    [Test]
    procedure JsonObject_ReadFrom_OutStreamWriteUtf8_Used_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) with its answer used of a document that OutStream.Write(Text) wrote on a UTF-8 stream (one zero byte after it) reads {"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}.
    begin
        Initialize();
        WriteDocument('{"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}', TextEncoding::UTF8);
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_OutStreamWriteUtf8_Statement_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream), used as a statement, of a document that OutStream.Write(Text) wrote on a UTF-8 stream (one zero byte after it) reads {"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}.
    begin
        Initialize();
        WriteDocument('{"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}', TextEncoding::UTF8);
        ReadJsonObject(false);
        Observer.Expect('result', 'ret=Yes json={"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_OutStreamWriteMsDos_Used_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) with its answer used of a document that OutStream.Write(Text) wrote on a MS-DOS stream (one zero byte after it) reads {"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}.
    begin
        Initialize();
        WriteDocument('{"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}', TextEncoding::MSDos);
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_OutStreamWriteMsDos_Statement_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream), used as a statement, of a document that OutStream.Write(Text) wrote on a MS-DOS stream (one zero byte after it) reads {"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}.
    begin
        Initialize();
        WriteDocument('{"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}', TextEncoding::MSDos);
        ReadJsonObject(false);
        Observer.Expect('result', 'ret=Yes json={"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_OutStreamWriteWindows_Used_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) with its answer used of a document that OutStream.Write(Text) wrote on a Windows stream (one zero byte after it) reads {"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}.
    begin
        Initialize();
        WriteDocument('{"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}', TextEncoding::Windows);
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_OutStreamWriteWindows_Statement_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream), used as a statement, of a document that OutStream.Write(Text) wrote on a Windows stream (one zero byte after it) reads {"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}.
    begin
        Initialize();
        WriteDocument('{"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}', TextEncoding::Windows);
        ReadJsonObject(false);
        Observer.Expect('result', 'ret=Yes json={"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_NoZeroByteControl_ReadsDocument()
    // CLAIM: the control: JsonObject.ReadFrom(InStream) of the same document without a zero byte reads {"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}.
    begin
        Initialize();
        Fill('{"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ReadFrom_OutStreamWriteUtf8_Used_ReadsDocument()
    // CLAIM: JsonToken.ReadFrom(InStream) with its answer used of a document that OutStream.Write(Text) wrote on a UTF-8 stream (one zero byte after it) reads {"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}.
    begin
        Initialize();
        WriteDocument('{"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}', TextEncoding::UTF8);
        ReadJsonToken(true);
        Observer.Expect('result', 'ret=Yes json={"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ReadFrom_OutStreamWriteUtf8_Statement_ReadsDocument()
    // CLAIM: JsonToken.ReadFrom(InStream), used as a statement, of a document that OutStream.Write(Text) wrote on a UTF-8 stream (one zero byte after it) reads {"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}.
    begin
        Initialize();
        WriteDocument('{"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}', TextEncoding::UTF8);
        ReadJsonToken(false);
        Observer.Expect('result', 'ret=Yes json={"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ReadFrom_OutStreamWriteMsDos_Used_ReadsDocument()
    // CLAIM: JsonToken.ReadFrom(InStream) with its answer used of a document that OutStream.Write(Text) wrote on a MS-DOS stream (one zero byte after it) reads {"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}.
    begin
        Initialize();
        WriteDocument('{"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}', TextEncoding::MSDos);
        ReadJsonToken(true);
        Observer.Expect('result', 'ret=Yes json={"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ReadFrom_OutStreamWriteMsDos_Statement_ReadsDocument()
    // CLAIM: JsonToken.ReadFrom(InStream), used as a statement, of a document that OutStream.Write(Text) wrote on a MS-DOS stream (one zero byte after it) reads {"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}.
    begin
        Initialize();
        WriteDocument('{"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}', TextEncoding::MSDos);
        ReadJsonToken(false);
        Observer.Expect('result', 'ret=Yes json={"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ReadFrom_OutStreamWriteWindows_Used_ReadsDocument()
    // CLAIM: JsonToken.ReadFrom(InStream) with its answer used of a document that OutStream.Write(Text) wrote on a Windows stream (one zero byte after it) reads {"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}.
    begin
        Initialize();
        WriteDocument('{"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}', TextEncoding::Windows);
        ReadJsonToken(true);
        Observer.Expect('result', 'ret=Yes json={"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ReadFrom_OutStreamWriteWindows_Statement_ReadsDocument()
    // CLAIM: JsonToken.ReadFrom(InStream), used as a statement, of a document that OutStream.Write(Text) wrote on a Windows stream (one zero byte after it) reads {"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}.
    begin
        Initialize();
        WriteDocument('{"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}', TextEncoding::Windows);
        ReadJsonToken(false);
        Observer.Expect('result', 'ret=Yes json={"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ReadFrom_NoZeroByteControl_ReadsDocument()
    // CLAIM: the control: JsonToken.ReadFrom(InStream) of the same document without a zero byte reads {"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}.
    begin
        Initialize();
        Fill('{"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}}');
        ReadJsonToken(true);
        Observer.Expect('result', 'ret=Yes json={"a":"b","n":1.5,"t":true,"z":null,"o":{"k":[1,-2]}} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_ReadFrom_OutStreamWriteUtf8_Used_ReadsDocument()
    // CLAIM: JsonArray.ReadFrom(InStream) with its answer used of a document that OutStream.Write(Text) wrote on a UTF-8 stream (one zero byte after it) reads ["b",1.5,true,null,{"k":-2}].
    begin
        Initialize();
        WriteDocument('["b",1.5,true,null,{"k":-2}]', TextEncoding::UTF8);
        ReadJsonArray(true);
        Observer.Expect('result', 'ret=Yes json=["b",1.5,true,null,{"k":-2}] eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_ReadFrom_OutStreamWriteUtf8_Statement_ReadsDocument()
    // CLAIM: JsonArray.ReadFrom(InStream), used as a statement, of a document that OutStream.Write(Text) wrote on a UTF-8 stream (one zero byte after it) reads ["b",1.5,true,null,{"k":-2}].
    begin
        Initialize();
        WriteDocument('["b",1.5,true,null,{"k":-2}]', TextEncoding::UTF8);
        ReadJsonArray(false);
        Observer.Expect('result', 'ret=Yes json=["b",1.5,true,null,{"k":-2}] eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_ReadFrom_OutStreamWriteMsDos_Used_ReadsDocument()
    // CLAIM: JsonArray.ReadFrom(InStream) with its answer used of a document that OutStream.Write(Text) wrote on a MS-DOS stream (one zero byte after it) reads ["b",1.5,true,null,{"k":-2}].
    begin
        Initialize();
        WriteDocument('["b",1.5,true,null,{"k":-2}]', TextEncoding::MSDos);
        ReadJsonArray(true);
        Observer.Expect('result', 'ret=Yes json=["b",1.5,true,null,{"k":-2}] eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_ReadFrom_OutStreamWriteMsDos_Statement_ReadsDocument()
    // CLAIM: JsonArray.ReadFrom(InStream), used as a statement, of a document that OutStream.Write(Text) wrote on a MS-DOS stream (one zero byte after it) reads ["b",1.5,true,null,{"k":-2}].
    begin
        Initialize();
        WriteDocument('["b",1.5,true,null,{"k":-2}]', TextEncoding::MSDos);
        ReadJsonArray(false);
        Observer.Expect('result', 'ret=Yes json=["b",1.5,true,null,{"k":-2}] eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_ReadFrom_OutStreamWriteWindows_Used_ReadsDocument()
    // CLAIM: JsonArray.ReadFrom(InStream) with its answer used of a document that OutStream.Write(Text) wrote on a Windows stream (one zero byte after it) reads ["b",1.5,true,null,{"k":-2}].
    begin
        Initialize();
        WriteDocument('["b",1.5,true,null,{"k":-2}]', TextEncoding::Windows);
        ReadJsonArray(true);
        Observer.Expect('result', 'ret=Yes json=["b",1.5,true,null,{"k":-2}] eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_ReadFrom_OutStreamWriteWindows_Statement_ReadsDocument()
    // CLAIM: JsonArray.ReadFrom(InStream), used as a statement, of a document that OutStream.Write(Text) wrote on a Windows stream (one zero byte after it) reads ["b",1.5,true,null,{"k":-2}].
    begin
        Initialize();
        WriteDocument('["b",1.5,true,null,{"k":-2}]', TextEncoding::Windows);
        ReadJsonArray(false);
        Observer.Expect('result', 'ret=Yes json=["b",1.5,true,null,{"k":-2}] eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_ReadFrom_NoZeroByteControl_ReadsDocument()
    // CLAIM: the control: JsonArray.ReadFrom(InStream) of the same document without a zero byte reads ["b",1.5,true,null,{"k":-2}].
    begin
        Initialize();
        Fill('["b",1.5,true,null,{"k":-2}]');
        ReadJsonArray(true);
        Observer.Expect('result', 'ret=Yes json=["b",1.5,true,null,{"k":-2}] eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ReadFrom_OutStreamWriteUtf8_Used_ReadsDocument()
    // CLAIM: JsonValue.ReadFrom(InStream) with its answer used of a document that OutStream.Write(Text) wrote on a UTF-8 stream (one zero byte after it) reads 1.5.
    begin
        Initialize();
        WriteDocument('1.5', TextEncoding::UTF8);
        ReadJsonValue(true);
        Observer.Expect('result', 'ret=Yes json=1.5 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ReadFrom_OutStreamWriteUtf8_Statement_ReadsDocument()
    // CLAIM: JsonValue.ReadFrom(InStream), used as a statement, of a document that OutStream.Write(Text) wrote on a UTF-8 stream (one zero byte after it) reads 1.5.
    begin
        Initialize();
        WriteDocument('1.5', TextEncoding::UTF8);
        ReadJsonValue(false);
        Observer.Expect('result', 'ret=Yes json=1.5 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ReadFrom_OutStreamWriteMsDos_Used_ReadsDocument()
    // CLAIM: JsonValue.ReadFrom(InStream) with its answer used of a document that OutStream.Write(Text) wrote on a MS-DOS stream (one zero byte after it) reads 1.5.
    begin
        Initialize();
        WriteDocument('1.5', TextEncoding::MSDos);
        ReadJsonValue(true);
        Observer.Expect('result', 'ret=Yes json=1.5 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ReadFrom_OutStreamWriteMsDos_Statement_ReadsDocument()
    // CLAIM: JsonValue.ReadFrom(InStream), used as a statement, of a document that OutStream.Write(Text) wrote on a MS-DOS stream (one zero byte after it) reads 1.5.
    begin
        Initialize();
        WriteDocument('1.5', TextEncoding::MSDos);
        ReadJsonValue(false);
        Observer.Expect('result', 'ret=Yes json=1.5 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ReadFrom_OutStreamWriteWindows_Used_ReadsDocument()
    // CLAIM: JsonValue.ReadFrom(InStream) with its answer used of a document that OutStream.Write(Text) wrote on a Windows stream (one zero byte after it) reads 1.5.
    begin
        Initialize();
        WriteDocument('1.5', TextEncoding::Windows);
        ReadJsonValue(true);
        Observer.Expect('result', 'ret=Yes json=1.5 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ReadFrom_OutStreamWriteWindows_Statement_ReadsDocument()
    // CLAIM: JsonValue.ReadFrom(InStream), used as a statement, of a document that OutStream.Write(Text) wrote on a Windows stream (one zero byte after it) reads 1.5.
    begin
        Initialize();
        WriteDocument('1.5', TextEncoding::Windows);
        ReadJsonValue(false);
        Observer.Expect('result', 'ret=Yes json=1.5 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ReadFrom_NoZeroByteControl_ReadsDocument()
    // CLAIM: the control: JsonValue.ReadFrom(InStream) of the same document without a zero byte reads 1.5.
    begin
        Initialize();
        Fill('1.5');
        ReadJsonValue(true);
        Observer.Expect('result', 'ret=Yes json=1.5 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_OutStreamWriteLengthUtf8_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of a document and more text that OutStream.Write(Text, Length) wrote on a UTF-8 stream (all 11 characters and one zero byte, although Length is 7) reads {"a":1}.
    begin
        Initialize();
        WriteWithLength('{"a":1}rest', 7, TextEncoding::UTF8, 12);
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":1} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_OutStreamWriteLengthMsDos_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of a document that OutStream.Write(Text, Length) wrote on an MS-DOS stream (the first 7 characters and one zero byte) reads {"a":1}.
    begin
        Initialize();
        WriteWithLength('{"a":1}rest', 7, TextEncoding::MSDos, 8);
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":1} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_TwoDocumentsWritten_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of two documents, each written with OutStream.Write(Text), reads {"a":1}.
    begin
        Initialize();
        WriteTwo('{"a":1}', '{"b":2}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":1} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_TwoZerosAfterDocument_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with two zero bytes after the document reads {"a":1}.
    begin
        Initialize();
        Fill('{"a":1}~~');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":1} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroAndBlankAfterDocument_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte and a space after the document reads {"a":1}.
    begin
        Initialize();
        Fill('{"a":1}~ ');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":1} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroBeforeDocument_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte before the document reads {"a":1}.
    begin
        Initialize();
        Fill('~{"a":1}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":1} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_BlankAndZeroBeforeDocument_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a space and a zero byte before the document reads {"a":1}.
    begin
        Initialize();
        Fill(' ~{"a":1}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":1} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroAfterOpeningBrace_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte after the opening brace reads {"a":1}.
    begin
        Initialize();
        Fill('{~"a":1}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":1} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroBeforeColon_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte before the colon reads {"a":1}.
    begin
        Initialize();
        Fill('{"a"~:1}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":1} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroAfterColon_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte after the colon reads {"a":1}.
    begin
        Initialize();
        Fill('{"a":~1}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":1} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroAfterInteger_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte after an integer reads {"a":12}.
    begin
        Initialize();
        Fill('{"a":12~}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":12} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroAfterDecimal_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte after a decimal reads {"a":1.5}.
    begin
        Initialize();
        Fill('{"a":1.5~}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":1.5} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroAfterNegative_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte after a negative number reads {"a":-1}.
    begin
        Initialize();
        Fill('{"a":-1~}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":-1} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroAfterString_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte after a string reads {"a":"b"}.
    begin
        Initialize();
        Fill('{"a":"b"~}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":"b"} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroAfterTrue_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte after true reads {"a":true}.
    begin
        Initialize();
        Fill('{"a":true~}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":true} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroAfterFalse_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte after false reads {"a":false}.
    begin
        Initialize();
        Fill('{"a":false~}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":false} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroAfterNull_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte after null reads {"a":null}.
    begin
        Initialize();
        Fill('{"a":null~}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":null} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroAfterComma_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte after a comma reads {"a":1,"b":2}.
    begin
        Initialize();
        Fill('{"a":1,~"b":2}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={"a":1,"b":2} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroInsideEmptyObject_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte inside an empty object reads {}.
    begin
        Initialize();
        Fill('{~}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=Yes json={} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroInsideInteger_ReturnsFalse()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte inside an integer answers false.
    begin
        Initialize();
        Fill('{"a":1~2}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroInsideDecimal_ReturnsFalse()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte inside a decimal answers false.
    begin
        Initialize();
        Fill('{"a":1.~5}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroAfterMinus_ReturnsFalse()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte after a minus sign answers false.
    begin
        Initialize();
        Fill('{"a":-~1}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroInsideTrue_ReturnsFalse()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte inside true answers false.
    begin
        Initialize();
        Fill('{"a":tr~ue}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroInsideNull_ReturnsFalse()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte inside null answers false.
    begin
        Initialize();
        Fill('{"a":nu~ll}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroInsteadOfClosingBrace_ReturnsFalse()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte in the place of the closing brace answers false.
    begin
        Initialize();
        Fill('{"a":1~');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroInsteadOfComma_ReturnsFalse()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with a zero byte in the place of a comma answers false.
    begin
        Initialize();
        Fill('{"a":1~"b":2}');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_OnlyZero_ReturnsFalse()
    // CLAIM: JsonObject.ReadFrom(InStream) of UTF-8 text with nothing but one zero byte answers false.
    begin
        Initialize();
        Fill('~');
        ReadJsonObject(true);
        Observer.Expect('result', 'ret=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_OnlyZero_Statement_Throws()
    // CLAIM: JsonObject.ReadFrom(InStream), used as a statement, of UTF-8 text with nothing but one zero byte raises an error.
    begin
        Initialize();
        Fill('~');
        ReadJsonObject(false);
        Observer.Expect('result', 'error The data does not represent a valid JSON token./InvalidJsonData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_ZeroInsideTrue_Statement_Throws()
    // CLAIM: JsonObject.ReadFrom(InStream), used as a statement, of UTF-8 text with a zero byte inside true raises an error.
    begin
        Initialize();
        Fill('{"a":tr~ue}');
        ReadJsonObject(false);
        Observer.Expect('result', 'error The data does not represent a valid JSON token./InvalidJsonData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_ReadFrom_ZeroAfterOpeningBracket_ReadsDocument()
    // CLAIM: JsonArray.ReadFrom(InStream) of UTF-8 text with a zero byte after the opening bracket reads [1].
    begin
        Initialize();
        Fill('[~1]');
        ReadJsonArray(true);
        Observer.Expect('result', 'ret=Yes json=[1] eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_ReadFrom_ZeroBeforeComma_ReadsDocument()
    // CLAIM: JsonArray.ReadFrom(InStream) of UTF-8 text with a zero byte before a comma reads [1,2].
    begin
        Initialize();
        Fill('[1~,2]');
        ReadJsonArray(true);
        Observer.Expect('result', 'ret=Yes json=[1,2] eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_ReadFrom_ZeroInsteadOfComma_ReturnsFalse()
    // CLAIM: JsonArray.ReadFrom(InStream) of UTF-8 text with a zero byte in the place of a comma answers false.
    begin
        Initialize();
        Fill('[1~2]');
        ReadJsonArray(true);
        Observer.Expect('result', 'ret=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonArray_ReadFrom_ZeroBetweenArrays_ReadsDocument()
    // CLAIM: JsonArray.ReadFrom(InStream) of UTF-8 text with a zero byte between two inner arrays reads [[1],[2]].
    begin
        Initialize();
        Fill('[[1],~[2]]');
        ReadJsonArray(true);
        Observer.Expect('result', 'ret=Yes json=[[1],[2]] eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ReadFrom_StringThenZero_ReadsDocument()
    // CLAIM: JsonToken.ReadFrom(InStream) of a string and a zero byte reads "b".
    begin
        Initialize();
        Fill('"b"~');
        ReadJsonToken(true);
        Observer.Expect('result', 'ret=Yes json="b" eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ReadFrom_IntegerThenZero_ReadsDocument()
    // CLAIM: JsonToken.ReadFrom(InStream) of an integer and a zero byte reads 12.
    begin
        Initialize();
        Fill('12~');
        ReadJsonToken(true);
        Observer.Expect('result', 'ret=Yes json=12 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ReadFrom_NegativeThenZero_ReadsDocument()
    // CLAIM: JsonToken.ReadFrom(InStream) of a negative number and a zero byte reads -1.
    begin
        Initialize();
        Fill('-1~');
        ReadJsonToken(true);
        Observer.Expect('result', 'ret=Yes json=-1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ReadFrom_TrueThenZero_ReadsDocument()
    // CLAIM: JsonToken.ReadFrom(InStream) of true and a zero byte reads true.
    begin
        Initialize();
        Fill('true~');
        ReadJsonToken(true);
        Observer.Expect('result', 'ret=Yes json=true eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ReadFrom_FalseThenZero_ReadsDocument()
    // CLAIM: JsonToken.ReadFrom(InStream) of false and a zero byte reads false.
    begin
        Initialize();
        Fill('false~');
        ReadJsonToken(true);
        Observer.Expect('result', 'ret=Yes json=false eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ReadFrom_NullThenZero_ReadsDocument()
    // CLAIM: JsonToken.ReadFrom(InStream) of null and a zero byte reads null.
    begin
        Initialize();
        Fill('null~');
        ReadJsonToken(true);
        Observer.Expect('result', 'ret=Yes json=null eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ReadFrom_ZeroThenInteger_ReadsDocument()
    // CLAIM: JsonToken.ReadFrom(InStream) of a zero byte and an integer reads 5.
    begin
        Initialize();
        Fill('~5');
        ReadJsonToken(true);
        Observer.Expect('result', 'ret=Yes json=5 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonToken_ReadFrom_ZeroInsideInteger_ReadsDocument()
    // CLAIM: JsonToken.ReadFrom(InStream) of an integer with a zero byte inside reads 1.
    begin
        Initialize();
        Fill('1~2');
        ReadJsonToken(true);
        Observer.Expect('result', 'ret=Yes json=1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ReadFrom_StringThenZero_ReadsDocument()
    // CLAIM: JsonValue.ReadFrom(InStream) of a string and a zero byte reads "b".
    begin
        Initialize();
        Fill('"b"~');
        ReadJsonValue(true);
        Observer.Expect('result', 'ret=Yes json="b" eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ReadFrom_IntegerThenZero_ReadsDocument()
    // CLAIM: JsonValue.ReadFrom(InStream) of an integer and a zero byte reads 12.
    begin
        Initialize();
        Fill('12~');
        ReadJsonValue(true);
        Observer.Expect('result', 'ret=Yes json=12 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ReadFrom_NegativeThenZero_ReadsDocument()
    // CLAIM: JsonValue.ReadFrom(InStream) of a negative number and a zero byte reads -1.
    begin
        Initialize();
        Fill('-1~');
        ReadJsonValue(true);
        Observer.Expect('result', 'ret=Yes json=-1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ReadFrom_TrueThenZero_ReadsDocument()
    // CLAIM: JsonValue.ReadFrom(InStream) of true and a zero byte reads true.
    begin
        Initialize();
        Fill('true~');
        ReadJsonValue(true);
        Observer.Expect('result', 'ret=Yes json=true eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ReadFrom_FalseThenZero_ReadsDocument()
    // CLAIM: JsonValue.ReadFrom(InStream) of false and a zero byte reads false.
    begin
        Initialize();
        Fill('false~');
        ReadJsonValue(true);
        Observer.Expect('result', 'ret=Yes json=false eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ReadFrom_NullThenZero_ReadsDocument()
    // CLAIM: JsonValue.ReadFrom(InStream) of null and a zero byte reads null.
    begin
        Initialize();
        Fill('null~');
        ReadJsonValue(true);
        Observer.Expect('result', 'ret=Yes json=null eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ReadFrom_ZeroThenInteger_ReadsDocument()
    // CLAIM: JsonValue.ReadFrom(InStream) of a zero byte and an integer reads 5.
    begin
        Initialize();
        Fill('~5');
        ReadJsonValue(true);
        Observer.Expect('result', 'ret=Yes json=5 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_ReadFrom_ZeroInsideInteger_ReadsDocument()
    // CLAIM: JsonValue.ReadFrom(InStream) of an integer with a zero byte inside reads 1.
    begin
        Initialize();
        Fill('1~2');
        ReadJsonValue(true);
        Observer.Expect('result', 'ret=Yes json=1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_BlobFieldAssignedFromTemporaryRecord_ReadsDocument()
    // CLAIM: JsonObject.ReadFrom(InStream), used as a statement, of a Blob field that got its document from OutStream.Write(Text) in a temporary record and then by an assignment, reads {"a":"b","n":1.5,"t":true}.
    begin
        Initialize();
        ReadAssignedBlob('{"a":"b","n":1.5,"t":true}');
        Observer.Expect('result', 'ret=Yes json={"a":"b","n":1.5,"t":true} eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_ReadFrom_TextReadWithInStreamRead_ReadsDocument()
    // CLAIM: the control: JsonObject.ReadFrom(Text) of the text that InStream.Read takes from the same stream, up to the zero byte, reads {"a":"b","n":1.5,"t":true}.
    begin
        Initialize();
        WriteDocument('{"a":"b","n":1.5,"t":true}', TextEncoding::UTF8);
        ReadThroughText();
        Observer.Expect('result', 'ret=Yes json={"a":"b","n":1.5,"t":true} eos=Yes');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "ALT Blob";
    begin
        Row.DeleteAll();
        Clear(Observer);
        Clear(TempBlob);
        ClearLastError();
    end;

    local procedure WriteDocument(Document: Text; Encoding: TextEncoding)
    var
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr, Encoding);
        OutStr.Write(Document);
        CheckLength(StrLen(Document) + 1);
    end;

    local procedure WriteWithLength(Document: Text; Length: Integer; Encoding: TextEncoding; ExpectedBytes: Integer)
    var
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr, Encoding);
        OutStr.Write(Document, Length);
        CheckLength(ExpectedBytes);
    end;

    local procedure WriteTwo(First: Text; Second: Text)
    var
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        OutStr.Write(First);
        OutStr.Write(Second);
        CheckLength(StrLen(First) + StrLen(Second) + 2);
    end;

    // Writes one byte per character; '~' is a zero byte.
    local procedure Fill(Document: Text)
    var
        OutStr: OutStream;
        Index: Integer;
        CharCode: Integer;
        B: Byte;
    begin
        TempBlob.CreateOutStream(OutStr);
        for Index := 1 to StrLen(Document) do begin
            CharCode := Document[Index];
            if Document[Index] = '~' then
                CharCode := 0;
            B := CharCode;
            OutStr.Write(B);
        end;
        CheckLength(StrLen(Document));
    end;

    // The bytes are the point of these tests, so a stream of another length stops the test.
    local procedure CheckLength(Expected: Integer)
    begin
        if TempBlob.Length() <> Expected then
            Error('The stream holds %1 bytes, not %2.', TempBlob.Length(), Expected);
    end;

    local procedure ReadAssignedBlob(Document: Text)
    var
        TempSource: Record "ALT Blob" temporary;
        Target: Record "ALT Blob";
        OutStr: OutStream;
        InStr: InStream;
        J: JsonObject;
        Out: Text;
    begin
        TempSource.Data.CreateOutStream(OutStr, TextEncoding::UTF8);
        OutStr.Write(Document);
        Target.Data := TempSource.Data;
        if Target.Data.Length() <> StrLen(Document) + 1 then
            Error('The assigned Blob holds %1 bytes, not %2.', Target.Data.Length(), StrLen(Document) + 1);
        Target.Data.CreateInStream(InStr);
        J.ReadFrom(InStr);
        J.WriteTo(Out);
        Observer.Observe('result', 'ret=Yes json=' + Out + ' eos=' + Format(InStr.EOS()));
    end;

    local procedure ReadThroughText()
    var
        InStr: InStream;
        J: JsonObject;
        Content: Text;
        Out: Text;
        Answer: Boolean;
    begin
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        InStr.Read(Content);
        Answer := J.ReadFrom(Content);
        J.WriteTo(Out);
        Observer.Observe('result', 'ret=' + Format(Answer) + ' json=' + Out + ' eos=' + Format(InStr.EOS()));
    end;

    local procedure ReadJsonObject(AnswerUsed: Boolean)
    var
        InStr: InStream;
        J: JsonObject;
        Answer: Boolean;
        Out: Text;
    begin
        TempBlob.CreateInStream(InStr);
        if AnswerUsed then
            Answer := J.ReadFrom(InStr)
        else begin
            if not TryReadJsonObject(InStr, J) then begin
                Observer.Observe('result', 'error ' + GetLastErrorText() + '/' + GetLastErrorCode());
                exit;
            end;
            Answer := true;
        end;
        if not Answer then begin
            Observer.Observe('result', 'ret=No');
            exit;
        end;
        J.WriteTo(Out);
        Observer.Observe('result', 'ret=Yes json=' + Out + ' eos=' + Format(InStr.EOS()));
    end;

    [TryFunction]
    local procedure TryReadJsonObject(var InStr: InStream; var J: JsonObject)
    begin
        J.ReadFrom(InStr);
    end;

    local procedure ReadJsonToken(AnswerUsed: Boolean)
    var
        InStr: InStream;
        J: JsonToken;
        Answer: Boolean;
        Out: Text;
    begin
        TempBlob.CreateInStream(InStr);
        if AnswerUsed then
            Answer := J.ReadFrom(InStr)
        else begin
            if not TryReadJsonToken(InStr, J) then begin
                Observer.Observe('result', 'error ' + GetLastErrorText() + '/' + GetLastErrorCode());
                exit;
            end;
            Answer := true;
        end;
        if not Answer then begin
            Observer.Observe('result', 'ret=No');
            exit;
        end;
        J.WriteTo(Out);
        Observer.Observe('result', 'ret=Yes json=' + Out + ' eos=' + Format(InStr.EOS()));
    end;

    [TryFunction]
    local procedure TryReadJsonToken(var InStr: InStream; var J: JsonToken)
    begin
        J.ReadFrom(InStr);
    end;

    local procedure ReadJsonArray(AnswerUsed: Boolean)
    var
        InStr: InStream;
        J: JsonArray;
        Answer: Boolean;
        Out: Text;
    begin
        TempBlob.CreateInStream(InStr);
        if AnswerUsed then
            Answer := J.ReadFrom(InStr)
        else begin
            if not TryReadJsonArray(InStr, J) then begin
                Observer.Observe('result', 'error ' + GetLastErrorText() + '/' + GetLastErrorCode());
                exit;
            end;
            Answer := true;
        end;
        if not Answer then begin
            Observer.Observe('result', 'ret=No');
            exit;
        end;
        J.WriteTo(Out);
        Observer.Observe('result', 'ret=Yes json=' + Out + ' eos=' + Format(InStr.EOS()));
    end;

    [TryFunction]
    local procedure TryReadJsonArray(var InStr: InStream; var J: JsonArray)
    begin
        J.ReadFrom(InStr);
    end;

    local procedure ReadJsonValue(AnswerUsed: Boolean)
    var
        InStr: InStream;
        J: JsonValue;
        Answer: Boolean;
        Out: Text;
    begin
        TempBlob.CreateInStream(InStr);
        if AnswerUsed then
            Answer := J.ReadFrom(InStr)
        else begin
            if not TryReadJsonValue(InStr, J) then begin
                Observer.Observe('result', 'error ' + GetLastErrorText() + '/' + GetLastErrorCode());
                exit;
            end;
            Answer := true;
        end;
        if not Answer then begin
            Observer.Observe('result', 'ret=No');
            exit;
        end;
        J.WriteTo(Out);
        Observer.Observe('result', 'ret=Yes json=' + Out + ' eos=' + Format(InStr.EOS()));
    end;

    [TryFunction]
    local procedure TryReadJsonValue(var InStr: InStream; var J: JsonValue)
    begin
        J.ReadFrom(InStr);
    end;
}
