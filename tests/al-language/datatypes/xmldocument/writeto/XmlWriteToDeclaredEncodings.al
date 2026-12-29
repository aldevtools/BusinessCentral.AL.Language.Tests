// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-outstream-method
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"; codeunit 77589 "XML StreamState Bytes" (XmlStreamBytes.al); System Application codeunit "Temp Blob".
// Probe (al-runner issue 10603): XmlDocument.WriteTo(OutStream) of documents that declare an encoding other than utf-8 and iso-8859-1: utf-16, utf-32, windows-1252,
//   us-ascii and other names and spellings, characters outside ASCII, a line feed after the declaration, the WriteTo(Text) / ReadFrom round trip, documents built with
//   XmlDeclaration.Create, and utf-16 and utf-32 documents written to OutStreams of every TextEncoding.
//   Facts: the stream holds the document in the encoding it declares (measured on a UTF8 OutStream; for utf-16 and utf-32 documents also on the default, UTF16, Windows and MSDos OutStreams, where the bytes are the same): utf-8 as UTF-8 with byte order mark, utf-16 and utf-32 as
//   little endian with byte order mark, iso-8859-1, windows-1252 and us-ascii as single bytes without one. A character the encoding cannot hold is written as a character
//   reference (iso-8859-1: U+20AC, us-ascii: U+00E4 and U+20AC). A document without a declaration, or with a declaration without encoding, is written as UTF-8 with byte
//   order mark and encoding="utf-8" although WriteTo(Text) shows utf-16. A name BC does not know is written as UTF-16 and kept in the declaration. WriteTo did not
//   raise in any cell. Names are written as spelled in the document.
//   Not repeated: utf-8 and iso-8859-1 documents of datatypes/xmldocument/writeto/XMLStreamStateWriters.Codeunit.al, XmlDeclaration.Create with utf-8, UTF-8, utf-16,
//   ISO-8859-1, iso-8859-1 and Windows-1252 in datatypes/xmldocument/writeto/DeXmlWriteLeads.al, and the parsed utf-8 document in datatypes/xmldocument/writeto/TestXmlDocumentWriteToOutStreamContracts.al.
//   Text_Encoding_Stream_Utf16 in LTXmTEntitiesMisc.Codeunit.al writes a parsed utf-16 document to a default stream and reads its first characters; the cells here
//   pin every byte, and for utf-16 and utf-32 documents the other OutStreams.
// BC versions: 27, 28, 29

codeunit 69660 "XML WriteTo Declared Encodings"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Cells below are named after the declaration written in the XML text. P: parsed with XmlDocument.ReadFrom(Text); L: line feed after the declaration;
    // RT: WriteTo(Text), then ReadFrom of that text, then WriteTo(OutStream); X: built with XmlDeclaration.Create('1.0', <encoding>, '').
    // Per cell: text = WriteTo(Text) with CR and LF as \r and \n; len = length of the stream; bytes = every byte, hex, read with InStream.Read(Byte);
    // read = whether ReadText with TextEncoding::UTF8 reads the stream to its end.

    [Test]
    procedure XmlDocument_WriteToOutStream_ParsedUtf8Spellings_WritesUtf8WithByteOrderMark()
    // CLAIM: a parsed document that declares UTF-8 or Utf-8, or declares no encoding, is written to a UTF8 OutStream as UTF-8 with a byte order mark (48 bytes) and the declaration as spelled; with no encoding declared the stream says encoding="utf-8" although WriteTo(Text) shows utf-16.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ParsedCell(Observer, 'P utf8 upper', '<?xml version="1.0" encoding="UTF-8"?><r/>', 1);
        ParsedCell(Observer, 'P utf8 mixed', '<?xml version="1.0" encoding="Utf-8"?><r/>', 1);
        ParsedCell(Observer, 'P declaration without encoding', '<?xml version="1.0"?><r/>', 1);
        Observer.Expect('P utf8 upper text', '<?xml version="1.0" encoding="UTF-8"?>\r\n<r />');
        Observer.Expect('P utf8 upper len', '48');
        Observer.Expect('P utf8 upper bytes', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D225554462D38223F3E0D0A3C72202F3E');
        Observer.Expect('P utf8 upper read', 'ok');
        Observer.Expect('P utf8 mixed text', '<?xml version="1.0" encoding="Utf-8"?>\r\n<r />');
        Observer.Expect('P utf8 mixed len', '48');
        Observer.Expect('P utf8 mixed bytes', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D225574662D38223F3E0D0A3C72202F3E');
        Observer.Expect('P utf8 mixed read', 'ok');
        Observer.Expect('P declaration without encoding text', '<?xml version="1.0" encoding="utf-16"?>\r\n<r />');
        Observer.Expect('P declaration without encoding len', '48');
        Observer.Expect('P declaration without encoding bytes', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C72202F3E');
        Observer.Expect('P declaration without encoding read', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocument_WriteToOutStream_ParsedUtf16Spellings_WritesUtf16WithByteOrderMark()
    // CLAIM: a parsed document that declares utf-16, UTF-16 or Utf-16 is written to a UTF8 OutStream as little endian UTF-16 with a byte order mark (94 bytes) and the declaration as spelled.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ParsedCell(Observer, 'P utf16 lower', '<?xml version="1.0" encoding="utf-16"?><r/>', 1);
        ParsedCell(Observer, 'P utf16 upper', '<?xml version="1.0" encoding="UTF-16"?><r/>', 1);
        ParsedCell(Observer, 'P utf16 mixed', '<?xml version="1.0" encoding="Utf-16"?><r/>', 1);
        Observer.Expect('P utf16 lower text', '<?xml version="1.0" encoding="utf-16"?>\r\n<r />');
        Observer.Expect('P utf16 lower len', '94');
        Observer.Expect('P utf16 lower bytes', 'FFFE3C003F0078006D006C002000760065007200730069006F006E003D00220031002E0030002200200065006E0063006F00640069006E0067003D0022007500740066002D003100360022003F003E000D000A003C00720020002F003E00');
        Observer.Expect('P utf16 lower read', 'error');
        Observer.Expect('P utf16 upper text', '<?xml version="1.0" encoding="UTF-16"?>\r\n<r />');
        Observer.Expect('P utf16 upper len', '94');
        Observer.Expect('P utf16 upper bytes', 'FFFE3C003F0078006D006C002000760065007200730069006F006E003D00220031002E0030002200200065006E0063006F00640069006E0067003D0022005500540046002D003100360022003F003E000D000A003C00720020002F003E00');
        Observer.Expect('P utf16 upper read', 'error');
        Observer.Expect('P utf16 mixed text', '<?xml version="1.0" encoding="Utf-16"?>\r\n<r />');
        Observer.Expect('P utf16 mixed len', '94');
        Observer.Expect('P utf16 mixed bytes', 'FFFE3C003F0078006D006C002000760065007200730069006F006E003D00220031002E0030002200200065006E0063006F00640069006E0067003D0022005500740066002D003100360022003F003E000D000A003C00720020002F003E00');
        Observer.Expect('P utf16 mixed read', 'error');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocument_WriteToOutStream_ParsedUtf32Spellings_WritesUtf32WithByteOrderMark()
    // CLAIM: a parsed document that declares utf-32 or UTF-32 is written to a UTF8 OutStream as little endian UTF-32 with a byte order mark (188 bytes) and the declaration as spelled.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ParsedCell(Observer, 'P utf32 lower', '<?xml version="1.0" encoding="utf-32"?><r/>', 1);
        ParsedCell(Observer, 'P utf32 upper', '<?xml version="1.0" encoding="UTF-32"?><r/>', 1);
        Observer.Expect('P utf32 lower text', '<?xml version="1.0" encoding="utf-32"?>\r\n<r />');
        Observer.Expect('P utf32 lower len', '188');
        Observer.Expect('P utf32 lower bytes', 'FFFE00003C0000003F000000780000006D0000006C0000002000000076000000650000007200000073000000690000006F0000006E0000003D00000022000000310000002E000000300000002200000020000000650000006E000000630000006F00000064000000690000006E000000670000003D000000220000007500000074000000660000002D0000003300000032000000220000003F0000003E0000000D0000000A0000003C00000072000000200000002F0000003E000000');
        Observer.Expect('P utf32 lower read', 'error');
        Observer.Expect('P utf32 upper text', '<?xml version="1.0" encoding="UTF-32"?>\r\n<r />');
        Observer.Expect('P utf32 upper len', '188');
        Observer.Expect('P utf32 upper bytes', 'FFFE00003C0000003F000000780000006D0000006C0000002000000076000000650000007200000073000000690000006F0000006E0000003D00000022000000310000002E000000300000002200000020000000650000006E000000630000006F00000064000000690000006E000000670000003D000000220000005500000054000000460000002D0000003300000032000000220000003F0000003E0000000D0000000A0000003C00000072000000200000002F0000003E000000');
        Observer.Expect('P utf32 upper read', 'error');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocument_WriteToOutStream_ParsedSingleByteEncodings_AsciiContent_WritesPlainBytesWithoutByteOrderMark()
    // CLAIM: a parsed document with ASCII content that declares iso-8859-1, windows-1252 or us-ascii, each in two spellings, is written to a UTF8 OutStream as single bytes without a byte order mark (50, 52 and 48 bytes) and the declaration as spelled.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ParsedCell(Observer, 'P iso-8859-1 lower', '<?xml version="1.0" encoding="iso-8859-1"?><r/>', 1);
        ParsedCell(Observer, 'P iso-8859-1 upper', '<?xml version="1.0" encoding="ISO-8859-1"?><r/>', 1);
        ParsedCell(Observer, 'P windows-1252 lower', '<?xml version="1.0" encoding="windows-1252"?><r/>', 1);
        ParsedCell(Observer, 'P windows-1252 mixed', '<?xml version="1.0" encoding="Windows-1252"?><r/>', 1);
        ParsedCell(Observer, 'P us-ascii lower', '<?xml version="1.0" encoding="us-ascii"?><r/>', 1);
        ParsedCell(Observer, 'P us-ascii upper', '<?xml version="1.0" encoding="US-ASCII"?><r/>', 1);
        Observer.Expect('P iso-8859-1 lower text', '<?xml version="1.0" encoding="iso-8859-1"?>\r\n<r />');
        Observer.Expect('P iso-8859-1 lower len', '50');
        Observer.Expect('P iso-8859-1 lower bytes', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D31223F3E0D0A3C72202F3E');
        Observer.Expect('P iso-8859-1 lower read', 'ok');
        Observer.Expect('P iso-8859-1 upper text', '<?xml version="1.0" encoding="ISO-8859-1"?>\r\n<r />');
        Observer.Expect('P iso-8859-1 upper len', '50');
        Observer.Expect('P iso-8859-1 upper bytes', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2249534F2D383835392D31223F3E0D0A3C72202F3E');
        Observer.Expect('P iso-8859-1 upper read', 'ok');
        Observer.Expect('P windows-1252 lower text', '<?xml version="1.0" encoding="windows-1252"?>\r\n<r />');
        Observer.Expect('P windows-1252 lower len', '52');
        Observer.Expect('P windows-1252 lower bytes', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2277696E646F77732D31323532223F3E0D0A3C72202F3E');
        Observer.Expect('P windows-1252 lower read', 'ok');
        Observer.Expect('P windows-1252 mixed text', '<?xml version="1.0" encoding="Windows-1252"?>\r\n<r />');
        Observer.Expect('P windows-1252 mixed len', '52');
        Observer.Expect('P windows-1252 mixed bytes', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2257696E646F77732D31323532223F3E0D0A3C72202F3E');
        Observer.Expect('P windows-1252 mixed read', 'ok');
        Observer.Expect('P us-ascii lower text', '<?xml version="1.0" encoding="us-ascii"?>\r\n<r />');
        Observer.Expect('P us-ascii lower len', '48');
        Observer.Expect('P us-ascii lower bytes', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2275732D6173636969223F3E0D0A3C72202F3E');
        Observer.Expect('P us-ascii lower read', 'ok');
        Observer.Expect('P us-ascii upper text', '<?xml version="1.0" encoding="US-ASCII"?>\r\n<r />');
        Observer.Expect('P us-ascii upper len', '48');
        Observer.Expect('P us-ascii upper bytes', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2255532D4153434949223F3E0D0A3C72202F3E');
        Observer.Expect('P us-ascii upper read', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocument_WriteToOutStream_ParsedUnknownEncodingName_WritesUtf16WithByteOrderMark()
    // CLAIM: a parsed document that declares an encoding name BC does not know (nope) is written to a UTF8 OutStream as little endian UTF-16 with a byte order mark (90 bytes) and keeps the name in the declaration.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ParsedCell(Observer, 'P unknown name', '<?xml version="1.0" encoding="nope"?><r/>', 1);
        Observer.Expect('P unknown name text', '<?xml version="1.0" encoding="nope"?>\r\n<r />');
        Observer.Expect('P unknown name len', '90');
        Observer.Expect('P unknown name bytes', 'FFFE3C003F0078006D006C002000760065007200730069006F006E003D00220031002E0030002200200065006E0063006F00640069006E0067003D0022006E006F007000650022003F003E000D000A003C00720020002F003E00');
        Observer.Expect('P unknown name read', 'error');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocument_WriteToOutStream_ParsedNonAsciiContent_BytesPerDeclaredEncoding()
    // CLAIM: the characters U+00E4 and U+20AC of a parsed document are written to a UTF8 OutStream as C3A4 E282AC (utf-8), E400 AC20 (utf-16), E4 and a character reference (iso-8859-1), E4 and 80 (windows-1252) and two character references (us-ascii).
    var
        Observer: Codeunit "Probe Observer";
    begin
        ParsedCell(Observer, 'P utf8 non-ascii', '<?xml version="1.0" encoding="utf-8"?><r>' + NonAscii() + '</r>', 1);
        ParsedCell(Observer, 'P utf16 non-ascii', '<?xml version="1.0" encoding="utf-16"?><r>' + NonAscii() + '</r>', 1);
        ParsedCell(Observer, 'P iso-8859-1 non-ascii', '<?xml version="1.0" encoding="iso-8859-1"?><r>' + NonAscii() + '</r>', 1);
        ParsedCell(Observer, 'P windows-1252 non-ascii', '<?xml version="1.0" encoding="windows-1252"?><r>' + NonAscii() + '</r>', 1);
        ParsedCell(Observer, 'P us-ascii non-ascii', '<?xml version="1.0" encoding="us-ascii"?><r>' + NonAscii() + '</r>', 1);
        Observer.Expect('P utf8 non-ascii text', '<?xml version="1.0" encoding="utf-8"?>\r\n<r><U+00E4><U+20AC></r>');
        Observer.Expect('P utf8 non-ascii len', '55');
        Observer.Expect('P utf8 non-ascii bytes', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C723EC3A4E282AC3C2F723E');
        Observer.Expect('P utf8 non-ascii read', 'ok');
        Observer.Expect('P utf16 non-ascii text', '<?xml version="1.0" encoding="utf-16"?>\r\n<r><U+00E4><U+20AC></r>');
        Observer.Expect('P utf16 non-ascii len', '102');
        Observer.Expect('P utf16 non-ascii bytes', 'FFFE3C003F0078006D006C002000760065007200730069006F006E003D00220031002E0030002200200065006E0063006F00640069006E0067003D0022007500740066002D003100360022003F003E000D000A003C0072003E00E400AC203C002F0072003E00');
        Observer.Expect('P utf16 non-ascii read', 'error');
        Observer.Expect('P iso-8859-1 non-ascii text', '<?xml version="1.0" encoding="iso-8859-1"?>\r\n<r><U+00E4>&#x20AC;</r>');
        Observer.Expect('P iso-8859-1 non-ascii len', '61');
        Observer.Expect('P iso-8859-1 non-ascii bytes', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D31223F3E0D0A3C723EE4262378323041433B3C2F723E');
        Observer.Expect('P iso-8859-1 non-ascii read', 'error');
        Observer.Expect('P windows-1252 non-ascii text', '<?xml version="1.0" encoding="windows-1252"?>\r\n<r><U+00E4><U+20AC></r>');
        Observer.Expect('P windows-1252 non-ascii len', '56');
        Observer.Expect('P windows-1252 non-ascii bytes', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2277696E646F77732D31323532223F3E0D0A3C723EE4803C2F723E');
        Observer.Expect('P windows-1252 non-ascii read', 'error');
        Observer.Expect('P us-ascii non-ascii text', '<?xml version="1.0" encoding="us-ascii"?>\r\n<r>&#xE4;&#x20AC;</r>');
        Observer.Expect('P us-ascii non-ascii len', '64');
        Observer.Expect('P us-ascii non-ascii bytes', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2275732D6173636969223F3E0D0A3C723E26237845343B262378323041433B3C2F723E');
        Observer.Expect('P us-ascii non-ascii read', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocument_WriteToOutStream_LineFeedAfterDeclaration_SecondLineBreakOnlyWithEncodingAttribute()
    // CLAIM: a line feed after the declaration of a parsed document gives a second line break in the written text and in the bytes when the declaration has an encoding attribute (utf-8, utf-16, UTF-16, iso-8859-1), and none when it has no encoding attribute.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ParsedCell(Observer, 'L utf8 lower', '<?xml version="1.0" encoding="utf-8"?>' + LF() + '<r/>', 1);
        ParsedCell(Observer, 'L utf16 lower', '<?xml version="1.0" encoding="utf-16"?>' + LF() + '<r/>', 1);
        ParsedCell(Observer, 'L utf16 upper', '<?xml version="1.0" encoding="UTF-16"?>' + LF() + '<r/>', 1);
        ParsedCell(Observer, 'L iso-8859-1 lower', '<?xml version="1.0" encoding="iso-8859-1"?>' + LF() + '<r/>', 1);
        ParsedCell(Observer, 'L declaration without encoding', '<?xml version="1.0"?>' + LF() + '<r/>', 1);
        Observer.Expect('L utf8 lower text', '<?xml version="1.0" encoding="utf-8"?>\r\n\r\n<r />');
        Observer.Expect('L utf8 lower len', '50');
        Observer.Expect('L utf8 lower bytes', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A0D0A3C72202F3E');
        Observer.Expect('L utf8 lower read', 'ok');
        Observer.Expect('L utf16 lower text', '<?xml version="1.0" encoding="utf-16"?>\r\n\r\n<r />');
        Observer.Expect('L utf16 lower len', '98');
        Observer.Expect('L utf16 lower bytes', 'FFFE3C003F0078006D006C002000760065007200730069006F006E003D00220031002E0030002200200065006E0063006F00640069006E0067003D0022007500740066002D003100360022003F003E000D000A000D000A003C00720020002F003E00');
        Observer.Expect('L utf16 lower read', 'error');
        Observer.Expect('L utf16 upper text', '<?xml version="1.0" encoding="UTF-16"?>\r\n\r\n<r />');
        Observer.Expect('L utf16 upper len', '98');
        Observer.Expect('L utf16 upper bytes', 'FFFE3C003F0078006D006C002000760065007200730069006F006E003D00220031002E0030002200200065006E0063006F00640069006E0067003D0022005500540046002D003100360022003F003E000D000A000D000A003C00720020002F003E00');
        Observer.Expect('L utf16 upper read', 'error');
        Observer.Expect('L iso-8859-1 lower text', '<?xml version="1.0" encoding="iso-8859-1"?>\r\n\r\n<r />');
        Observer.Expect('L iso-8859-1 lower len', '52');
        Observer.Expect('L iso-8859-1 lower bytes', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D31223F3E0D0A0D0A3C72202F3E');
        Observer.Expect('L iso-8859-1 lower read', 'ok');
        Observer.Expect('L declaration without encoding text', '<?xml version="1.0" encoding="utf-16"?>\r\n<r />');
        Observer.Expect('L declaration without encoding len', '48');
        Observer.Expect('L declaration without encoding bytes', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C72202F3E');
        Observer.Expect('L declaration without encoding read', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocument_WriteToOutStream_AfterWriteToTextAndReadFrom_SecondLineBreakAndDeclaredEncoding()
    // CLAIM: a document written with WriteTo(Text) and read again with ReadFrom gets a second line break after the declaration when written to a UTF8 OutStream, and the stream keeps the declared encoding (utf-8, utf-16, iso-8859-1); a document without declaration, parsed or built, is written as utf-16.
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<r/>', Doc);
        RoundTripCell(Observer, 'RT no declaration parsed', Doc);
        XmlDocument.ReadFrom('<?xml version="1.0" encoding="utf-8"?><r/>', Doc);
        RoundTripCell(Observer, 'RT utf8 parsed', Doc);
        XmlDocument.ReadFrom('<?xml version="1.0" encoding="utf-16"?><r/>', Doc);
        RoundTripCell(Observer, 'RT utf16 parsed', Doc);
        XmlDocument.ReadFrom('<?xml version="1.0" encoding="iso-8859-1"?><r/>', Doc);
        RoundTripCell(Observer, 'RT iso-8859-1 parsed', Doc);
        Doc := XmlDocument.Create();
        Doc.Add(XmlElement.Create('r'));
        RoundTripCell(Observer, 'RT no declaration built', Doc);
        Observer.Expect('RT no declaration parsed first text', '<?xml version="1.0" encoding="utf-16"?>\r\n<r />');
        Observer.Expect('RT no declaration parsed text', '<?xml version="1.0" encoding="utf-16"?>\r\n\r\n<r />');
        Observer.Expect('RT no declaration parsed len', '98');
        Observer.Expect('RT no declaration parsed bytes', 'FFFE3C003F0078006D006C002000760065007200730069006F006E003D00220031002E0030002200200065006E0063006F00640069006E0067003D0022007500740066002D003100360022003F003E000D000A000D000A003C00720020002F003E00');
        Observer.Expect('RT no declaration parsed read', 'error');
        Observer.Expect('RT utf8 parsed first text', '<?xml version="1.0" encoding="utf-8"?>\r\n<r />');
        Observer.Expect('RT utf8 parsed text', '<?xml version="1.0" encoding="utf-8"?>\r\n\r\n<r />');
        Observer.Expect('RT utf8 parsed len', '50');
        Observer.Expect('RT utf8 parsed bytes', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A0D0A3C72202F3E');
        Observer.Expect('RT utf8 parsed read', 'ok');
        Observer.Expect('RT utf16 parsed first text', '<?xml version="1.0" encoding="utf-16"?>\r\n<r />');
        Observer.Expect('RT utf16 parsed text', '<?xml version="1.0" encoding="utf-16"?>\r\n\r\n<r />');
        Observer.Expect('RT utf16 parsed len', '98');
        Observer.Expect('RT utf16 parsed bytes', 'FFFE3C003F0078006D006C002000760065007200730069006F006E003D00220031002E0030002200200065006E0063006F00640069006E0067003D0022007500740066002D003100360022003F003E000D000A000D000A003C00720020002F003E00');
        Observer.Expect('RT utf16 parsed read', 'error');
        Observer.Expect('RT iso-8859-1 parsed first text', '<?xml version="1.0" encoding="iso-8859-1"?>\r\n<r />');
        Observer.Expect('RT iso-8859-1 parsed text', '<?xml version="1.0" encoding="iso-8859-1"?>\r\n\r\n<r />');
        Observer.Expect('RT iso-8859-1 parsed len', '52');
        Observer.Expect('RT iso-8859-1 parsed bytes', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D31223F3E0D0A0D0A3C72202F3E');
        Observer.Expect('RT iso-8859-1 parsed read', 'ok');
        Observer.Expect('RT no declaration built first text', '<?xml version="1.0" encoding="utf-16"?>\r\n<r />');
        Observer.Expect('RT no declaration built text', '<?xml version="1.0" encoding="utf-16"?>\r\n\r\n<r />');
        Observer.Expect('RT no declaration built len', '98');
        Observer.Expect('RT no declaration built bytes', 'FFFE3C003F0078006D006C002000760065007200730069006F006E003D00220031002E0030002200200065006E0063006F00640069006E0067003D0022007500740066002D003100360022003F003E000D000A000D000A003C00720020002F003E00');
        Observer.Expect('RT no declaration built read', 'error');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocument_WriteToOutStream_BuiltWithXmlDeclarationCreate_WritesTheDeclaredEncoding()
    // CLAIM: a document built with XmlDeclaration.Create('1.0', <encoding>, '') is written to a UTF8 OutStream in the declared encoding: UTF-16 and utf-32 with a byte order mark (122 and 244 bytes), windows-1252 and us-ascii as single bytes (66 and 62 bytes).
    var
        Observer: Codeunit "Probe Observer";
    begin
        BuiltCell(Observer, 'X utf16 upper', 'UTF-16', 1);
        BuiltCell(Observer, 'X utf32 lower', 'utf-32', 1);
        BuiltCell(Observer, 'X windows-1252 lower', 'windows-1252', 1);
        BuiltCell(Observer, 'X us-ascii lower', 'us-ascii', 1);
        Observer.Expect('X utf16 upper text', '<?xml version="1.0" encoding="UTF-16" standalone=""?>\r\n<r />');
        Observer.Expect('X utf16 upper len', '122');
        Observer.Expect('X utf16 upper bytes', 'FFFE3C003F0078006D006C002000760065007200730069006F006E003D00220031002E0030002200200065006E0063006F00640069006E0067003D0022005500540046002D0031003600220020007300740061006E00640061006C006F006E0065003D00220022003F003E000D000A003C00720020002F003E00');
        Observer.Expect('X utf16 upper read', 'error');
        Observer.Expect('X utf32 lower text', '<?xml version="1.0" encoding="utf-32" standalone=""?>\r\n<r />');
        Observer.Expect('X utf32 lower len', '244');
        Observer.Expect('X utf32 lower bytes', 'FFFE00003C0000003F000000780000006D0000006C0000002000000076000000650000007200000073000000690000006F0000006E0000003D00000022000000310000002E000000300000002200000020000000650000006E000000630000006F00000064000000690000006E000000670000003D000000220000007500000074000000660000002D000000330000003200000022000000200000007300000074000000610000006E00000064000000610000006C0000006F0000006E000000650000003D00000022000000220000003F0000003E0000000D0000000A0000003C00000072000000200000002F0000003E000000');
        Observer.Expect('X utf32 lower read', 'error');
        Observer.Expect('X windows-1252 lower text', '<?xml version="1.0" encoding="windows-1252" standalone=""?>\r\n<r />');
        Observer.Expect('X windows-1252 lower len', '66');
        Observer.Expect('X windows-1252 lower bytes', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2277696E646F77732D3132353222207374616E64616C6F6E653D22223F3E0D0A3C72202F3E');
        Observer.Expect('X windows-1252 lower read', 'ok');
        Observer.Expect('X us-ascii lower text', '<?xml version="1.0" encoding="us-ascii" standalone=""?>\r\n<r />');
        Observer.Expect('X us-ascii lower len', '62');
        Observer.Expect('X us-ascii lower bytes', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2275732D617363696922207374616E64616C6F6E653D22223F3E0D0A3C72202F3E');
        Observer.Expect('X us-ascii lower read', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocument_WriteToOutStream_Utf16AndUtf32Declarations_StreamEncodingIgnored()
    // CLAIM: the bytes of a parsed utf-16 or utf-32 document are the same (94 and 188 bytes, with a byte order mark) on an OutStream with the default, UTF16, Windows or MSDos encoding.
    var
        Observer: Codeunit "Probe Observer";
    begin
        ParsedCell(Observer, 'S utf16 default stream', '<?xml version="1.0" encoding="utf-16"?><r/>', 0);
        ParsedCell(Observer, 'S utf16 UTF16 stream', '<?xml version="1.0" encoding="utf-16"?><r/>', 2);
        ParsedCell(Observer, 'S utf16 Windows stream', '<?xml version="1.0" encoding="utf-16"?><r/>', 3);
        ParsedCell(Observer, 'S utf16 MSDos stream', '<?xml version="1.0" encoding="utf-16"?><r/>', 4);
        ParsedCell(Observer, 'S utf32 default stream', '<?xml version="1.0" encoding="utf-32"?><r/>', 0);
        ParsedCell(Observer, 'S utf32 UTF16 stream', '<?xml version="1.0" encoding="utf-32"?><r/>', 2);
        ParsedCell(Observer, 'S utf32 Windows stream', '<?xml version="1.0" encoding="utf-32"?><r/>', 3);
        ParsedCell(Observer, 'S utf32 MSDos stream', '<?xml version="1.0" encoding="utf-32"?><r/>', 4);
        Observer.Expect('S utf16 default stream text', '<?xml version="1.0" encoding="utf-16"?>\r\n<r />');
        Observer.Expect('S utf16 default stream len', '94');
        Observer.Expect('S utf16 default stream bytes', 'FFFE3C003F0078006D006C002000760065007200730069006F006E003D00220031002E0030002200200065006E0063006F00640069006E0067003D0022007500740066002D003100360022003F003E000D000A003C00720020002F003E00');
        Observer.Expect('S utf16 default stream read', 'error');
        Observer.Expect('S utf16 UTF16 stream text', '<?xml version="1.0" encoding="utf-16"?>\r\n<r />');
        Observer.Expect('S utf16 UTF16 stream len', '94');
        Observer.Expect('S utf16 UTF16 stream bytes', 'FFFE3C003F0078006D006C002000760065007200730069006F006E003D00220031002E0030002200200065006E0063006F00640069006E0067003D0022007500740066002D003100360022003F003E000D000A003C00720020002F003E00');
        Observer.Expect('S utf16 UTF16 stream read', 'error');
        Observer.Expect('S utf16 Windows stream text', '<?xml version="1.0" encoding="utf-16"?>\r\n<r />');
        Observer.Expect('S utf16 Windows stream len', '94');
        Observer.Expect('S utf16 Windows stream bytes', 'FFFE3C003F0078006D006C002000760065007200730069006F006E003D00220031002E0030002200200065006E0063006F00640069006E0067003D0022007500740066002D003100360022003F003E000D000A003C00720020002F003E00');
        Observer.Expect('S utf16 Windows stream read', 'error');
        Observer.Expect('S utf16 MSDos stream text', '<?xml version="1.0" encoding="utf-16"?>\r\n<r />');
        Observer.Expect('S utf16 MSDos stream len', '94');
        Observer.Expect('S utf16 MSDos stream bytes', 'FFFE3C003F0078006D006C002000760065007200730069006F006E003D00220031002E0030002200200065006E0063006F00640069006E0067003D0022007500740066002D003100360022003F003E000D000A003C00720020002F003E00');
        Observer.Expect('S utf16 MSDos stream read', 'error');
        Observer.Expect('S utf32 default stream text', '<?xml version="1.0" encoding="utf-32"?>\r\n<r />');
        Observer.Expect('S utf32 default stream len', '188');
        Observer.Expect('S utf32 default stream bytes', 'FFFE00003C0000003F000000780000006D0000006C0000002000000076000000650000007200000073000000690000006F0000006E0000003D00000022000000310000002E000000300000002200000020000000650000006E000000630000006F00000064000000690000006E000000670000003D000000220000007500000074000000660000002D0000003300000032000000220000003F0000003E0000000D0000000A0000003C00000072000000200000002F0000003E000000');
        Observer.Expect('S utf32 default stream read', 'error');
        Observer.Expect('S utf32 UTF16 stream text', '<?xml version="1.0" encoding="utf-32"?>\r\n<r />');
        Observer.Expect('S utf32 UTF16 stream len', '188');
        Observer.Expect('S utf32 UTF16 stream bytes', 'FFFE00003C0000003F000000780000006D0000006C0000002000000076000000650000007200000073000000690000006F0000006E0000003D00000022000000310000002E000000300000002200000020000000650000006E000000630000006F00000064000000690000006E000000670000003D000000220000007500000074000000660000002D0000003300000032000000220000003F0000003E0000000D0000000A0000003C00000072000000200000002F0000003E000000');
        Observer.Expect('S utf32 UTF16 stream read', 'error');
        Observer.Expect('S utf32 Windows stream text', '<?xml version="1.0" encoding="utf-32"?>\r\n<r />');
        Observer.Expect('S utf32 Windows stream len', '188');
        Observer.Expect('S utf32 Windows stream bytes', 'FFFE00003C0000003F000000780000006D0000006C0000002000000076000000650000007200000073000000690000006F0000006E0000003D00000022000000310000002E000000300000002200000020000000650000006E000000630000006F00000064000000690000006E000000670000003D000000220000007500000074000000660000002D0000003300000032000000220000003F0000003E0000000D0000000A0000003C00000072000000200000002F0000003E000000');
        Observer.Expect('S utf32 Windows stream read', 'error');
        Observer.Expect('S utf32 MSDos stream text', '<?xml version="1.0" encoding="utf-32"?>\r\n<r />');
        Observer.Expect('S utf32 MSDos stream len', '188');
        Observer.Expect('S utf32 MSDos stream bytes', 'FFFE00003C0000003F000000780000006D0000006C0000002000000076000000650000007200000073000000690000006F0000006E0000003D00000022000000310000002E000000300000002200000020000000650000006E000000630000006F00000064000000690000006E000000670000003D000000220000007500000074000000660000002D0000003300000032000000220000003F0000003E0000000D0000000A0000003C00000072000000200000002F0000003E000000');
        Observer.Expect('S utf32 MSDos stream read', 'error');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocument_WriteToOutStream_ParsedLatin1AndIso885915_NonAsciiContent_WritesSingleBytesWithoutByteOrderMark()
    // CLAIM: a parsed document with the characters U+00E4 and U+20AC that declares latin1 or iso-8859-15 is written to a UTF8 OutStream as single bytes without a byte order mark: latin1 as E4 and a character reference (57 bytes), iso-8859-15 as E4 and A4 (55 bytes).
    var
        Observer: Codeunit "Probe Observer";
    begin
        ParsedCell(Observer, 'P latin1 non-ascii', '<?xml version="1.0" encoding="latin1"?><r>' + NonAscii() + '</r>', 1);
        ParsedCell(Observer, 'P iso-8859-15 non-ascii', '<?xml version="1.0" encoding="iso-8859-15"?><r>' + NonAscii() + '</r>', 1);
        Observer.Expect('P latin1 non-ascii text', '<?xml version="1.0" encoding="latin1"?>\r\n<r><U+00E4>&#x20AC;</r>');
        Observer.Expect('P latin1 non-ascii len', '57');
        Observer.Expect('P latin1 non-ascii bytes', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D226C6174696E31223F3E0D0A3C723EE4262378323041433B3C2F723E');
        Observer.Expect('P latin1 non-ascii read', 'error');
        Observer.Expect('P iso-8859-15 non-ascii text', '<?xml version="1.0" encoding="iso-8859-15"?>\r\n<r><U+00E4><U+20AC></r>');
        Observer.Expect('P iso-8859-15 non-ascii len', '55');
        Observer.Expect('P iso-8859-15 non-ascii bytes', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3135223F3E0D0A3C723EE4A43C2F723E');
        Observer.Expect('P iso-8859-15 non-ascii read', 'error');
        Observer.Verify();
    end;

    // StreamKind: 0 default, 1 UTF8, 2 UTF16, 3 Windows, 4 MSDos.
    local procedure ParsedCell(var Observer: Codeunit "Probe Observer"; Name: Text; Xml: Text; StreamKind: Integer)
    var
        Doc: XmlDocument;
    begin
        if not XmlDocument.ReadFrom(Xml, Doc) then begin
            Observer.Observe(Name + ' readfrom', 'No');
            exit;
        end;
        WriteCell(Observer, Name, Doc, StreamKind);
    end;

    local procedure BuiltCell(var Observer: Codeunit "Probe Observer"; Name: Text; Encoding: Text; StreamKind: Integer)
    var
        Doc: XmlDocument;
    begin
        Doc := XmlDocument.Create();
        Doc.SetDeclaration(XmlDeclaration.Create('1.0', Encoding, ''));
        Doc.Add(XmlElement.Create('r'));
        WriteCell(Observer, Name, Doc, StreamKind);
    end;

    local procedure RoundTripCell(var Observer: Codeunit "Probe Observer"; Name: Text; var Doc: XmlDocument)
    var
        Txt: Text;
        Doc2: XmlDocument;
    begin
        Doc.WriteTo(Txt);
        Observer.Observe(Name + ' first text', Show(Txt));
        if not XmlDocument.ReadFrom(Txt, Doc2) then begin
            Observer.Observe(Name + ' readfrom', 'No');
            exit;
        end;
        WriteCell(Observer, Name, Doc2, 1);
    end;

    local procedure WriteCell(var Observer: Codeunit "Probe Observer"; Name: Text; var Doc: XmlDocument; StreamKind: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        Txt: Text;
    begin
        Doc.WriteTo(Txt);
        Observer.Observe(Name + ' text', Show(Txt));
        ClearLastError();
        if not TryWrite(Doc, TempBlob, StreamKind) then begin
            Observer.Observe(Name + ' writeto', 'error ' + GetLastErrorCode());
            ClearLastError();
            exit;
        end;
        Observer.Observe(Name + ' len', Format(TempBlob.Length()));
        Observer.Observe(Name + ' bytes', Bytes(TempBlob));
        if TryReadUtf8(TempBlob) then
            Observer.Observe(Name + ' read', 'ok')
        else
            Observer.Observe(Name + ' read', 'error');
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryWrite(var Doc: XmlDocument; var TempBlob: Codeunit "Temp Blob"; StreamKind: Integer)
    var
        OutS: OutStream;
    begin
        case StreamKind of
            0:
                TempBlob.CreateOutStream(OutS);
            1:
                TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
            2:
                TempBlob.CreateOutStream(OutS, TextEncoding::UTF16);
            3:
                TempBlob.CreateOutStream(OutS, TextEncoding::Windows);
            4:
                TempBlob.CreateOutStream(OutS, TextEncoding::MSDos);
        end;
        Doc.WriteTo(OutS);
    end;

    [TryFunction]
    local procedure TryReadUtf8(var TempBlob: Codeunit "Temp Blob")
    var
        InS: InStream;
        Part: Text;
    begin
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do
            InS.ReadText(Part);
    end;

    local procedure Bytes(var TempBlob: Codeunit "Temp Blob"): Text
    var
        Helper: Codeunit "XML StreamState Bytes";
    begin
        exit(Helper.Dump(TempBlob));
    end;

    // Characters above U+007F as <U+XXXX>, so the asserted text is ASCII.
    local procedure Show(Value: Text): Text
    var
        Digits: Text;
        Result: Text;
        Code: Integer;
        I: Integer;
    begin
        Digits := '0123456789ABCDEF';
        for I := 1 to StrLen(Value) do begin
            Code := Value[I];
            if Code > 127 then
                Result += '<U+' + CopyStr(Digits, (Code div 4096) + 1, 1) + CopyStr(Digits, ((Code div 256) mod 16) + 1, 1) + CopyStr(Digits, ((Code div 16) mod 16) + 1, 1) + CopyStr(Digits, (Code mod 16) + 1, 1) + '>'
            else
                Result += CopyStr(Value, I, 1);
        end;
        exit(Result);
    end;

    local procedure NonAscii(): Text
    var
        Chars: Text[2];
    begin
        Chars[1] := 228;
        Chars[2] := 8364;
        exit(Chars);
    end;

    local procedure LF(): Text
    var
        C: Text[1];
    begin
        C[1] := 10;
        exit(C);
    end;
}
