// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-outstream-method
// Scope: in-scope
// Fixtures used: XmlWriteToPositionObjects.al; System Application codeunit "Temp Blob".
// Probe (al-runner issue 10603): where the next write through the same OutStream goes after XmlDocument.WriteTo(OutStream).
//   Measured on BC 28.5. The stream stands behind the byte order mark, the declaration and its CR LF when the declaration names an
//   encoding, else where the WriteTo began, so the next write overwrites the root element. Measured with WriteText, Write(Integer),
//   XmlElement.WriteTo, JsonObject.WriteTo, CopyStream, an XMLport, Query.SaveAsXml and a second XmlDocument.WriteTo as the next
//   write; Query.SaveAsCsv raises. The notation of the results is described in XmlWriteToPositionObjects.al.
// BC versions: 27, 28, 29

codeunit 96751 "XWP Next Write Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cells: Codeunit "XWP Cells";

    [Test]
    procedure WriteText_AfterParsedUtf16_OverwritesRoot()
    // [SCENARIO] utf-16 declared and parsed, then WriteText: the text overwrites the root behind the declaration.
    begin
        Is('first=94 blob=94:{FF}{FE}' + Cells.W16('<?xml version="1.0" encoding="utf-16"?>|') + 'ABC{00}' + Cells.W16(' />'), Cells.Cell('P', 'utf-16', 'W'));
    end;

    [Test]
    procedure WriteText_AfterParsedUtf16WithLineFeed_OverwritesRoot()
    // [SCENARIO] utf-16, line feed behind the declaration in the source, then WriteText.
    begin
        Is('first=98 blob=98:{FF}{FE}' + Cells.W16('<?xml version="1.0" encoding="utf-16"?>|') + 'ABC{00}' + Cells.W16('<r />'), Cells.Cell('L', 'utf-16', 'W'));
    end;

    [Test]
    procedure WriteText_AfterBuiltUtf16_OverwritesRoot()
    // [SCENARIO] utf-16 declaration built with XmlDeclaration.Create, then WriteText.
    begin
        Is('first=122 blob=122:{FF}{FE}' + Cells.W16('<?xml version="1.0" encoding="utf-16" standalone=""?>|') + 'ABC{00}' + Cells.W16(' />'), Cells.Cell('X', 'utf-16', 'W'));
    end;

    [Test]
    procedure WriteText_AfterParsedUtf32_OverwritesRoot()
    // [SCENARIO] utf-32 declared and parsed, then WriteText.
    begin
        Is('first=188 blob=188:{FF}{FE}{00}{00}' + Cells.W32('<?xml version="1.0" encoding="utf-32"?>|') + 'ABC{00}' + Cells.W32('r />'), Cells.Cell('P', 'utf-32', 'W'));
    end;

    [Test]
    procedure WriteText_AfterParsedUtf32WithLineFeed_OverwritesRoot()
    // [SCENARIO] utf-32, line feed behind the declaration in the source, then WriteText.
    begin
        Is('first=196 blob=196:{FF}{FE}{00}{00}' + Cells.W32('<?xml version="1.0" encoding="utf-32"?>|') + 'ABC{00}\n{00}{00}{00}' + Cells.W32('<r />'), Cells.Cell('L', 'utf-32', 'W'));
    end;

    [Test]
    procedure WriteText_AfterBuiltUtf32_OverwritesRoot()
    // [SCENARIO] utf-32 declaration built with XmlDeclaration.Create, then WriteText.
    begin
        Is('first=244 blob=244:{FF}{FE}{00}{00}' + Cells.W32('<?xml version="1.0" encoding="utf-32" standalone=""?>|') + 'ABC{00}' + Cells.W32('r />'), Cells.Cell('X', 'utf-32', 'W'));
    end;

    [Test]
    procedure WriteText_AfterParsedWindows1252_OverwritesRoot()
    // [SCENARIO] windows-1252 declared and parsed, then WriteText.
    begin
        Is('first=52 blob=52:<?xml version="1.0" encoding="windows-1252"?>\r\nABC/>', Cells.Cell('P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure WriteText_AfterParsedWindows1252WithLineFeed_OverwritesRoot()
    // [SCENARIO] windows-1252, line feed behind the declaration in the source, then WriteText.
    begin
        Is('first=54 blob=54:<?xml version="1.0" encoding="windows-1252"?>\r\nABCr />', Cells.Cell('L', 'windows-1252', 'W'));
    end;

    [Test]
    procedure WriteText_AfterBuiltWindows1252_OverwritesRoot()
    // [SCENARIO] windows-1252 declaration built with XmlDeclaration.Create, then WriteText.
    begin
        Is('first=66 blob=66:<?xml version="1.0" encoding="windows-1252" standalone=""?>\r\nABC/>', Cells.Cell('X', 'windows-1252', 'W'));
    end;

    [Test]
    procedure WriteText_AfterParsedUtf8_OverwritesRoot()
    // [SCENARIO] utf-8 declared and parsed, then WriteText.
    begin
        Is('first=48 blob=48:{EF}{BB}{BF}<?xml version="1.0" encoding="utf-8"?>\r\nABC/>', Cells.Cell('P', 'utf-8', 'W'));
    end;

    [Test]
    procedure WriteText_AfterParsedUtf8WithLineFeed_OverwritesRoot()
    // [SCENARIO] utf-8, line feed behind the declaration in the source, then WriteText.
    begin
        Is('first=50 blob=50:{EF}{BB}{BF}<?xml version="1.0" encoding="utf-8"?>\r\nABCr />', Cells.Cell('L', 'utf-8', 'W'));
    end;

    [Test]
    procedure WriteText_AfterBuiltUtf8_OverwritesRoot()
    // [SCENARIO] utf-8 declaration built with XmlDeclaration.Create, then WriteText.
    begin
        Is('first=62 blob=62:{EF}{BB}{BF}<?xml version="1.0" encoding="utf-8" standalone=""?>\r\nABC/>', Cells.Cell('X', 'utf-8', 'W'));
    end;

    [Test]
    procedure WriteText_AfterParsedIso88591_OverwritesRoot()
    // [SCENARIO] iso-8859-1 declared and parsed, then WriteText.
    begin
        Is('first=50 blob=50:<?xml version="1.0" encoding="iso-8859-1"?>\r\nABC/>', Cells.Cell('P', 'iso-8859-1', 'W'));
    end;

    [Test]
    procedure WriteText_AfterParsedIso88591WithLineFeed_OverwritesRoot()
    // [SCENARIO] iso-8859-1, line feed behind the declaration in the source, then WriteText.
    begin
        Is('first=52 blob=52:<?xml version="1.0" encoding="iso-8859-1"?>\r\nABCr />', Cells.Cell('L', 'iso-8859-1', 'W'));
    end;

    [Test]
    procedure WriteText_AfterBuiltIso88591_OverwritesRoot()
    // [SCENARIO] iso-8859-1 declaration built with XmlDeclaration.Create, then WriteText.
    begin
        Is('first=64 blob=64:<?xml version="1.0" encoding="iso-8859-1" standalone=""?>\r\nABC/>', Cells.Cell('X', 'iso-8859-1', 'W'));
    end;

    [Test]
    procedure WriteText_AfterParsedUpperCaseUtf8_OverwritesRoot()
    // [SCENARIO] The declared name is spelled UTF-8.
    begin
        Is('first=48 blob=48:{EF}{BB}{BF}<?xml version="1.0" encoding="UTF-8"?>\r\nABC/>', Cells.Cell('P', 'UTF-8', 'W'));
    end;

    [Test]
    procedure WriteText_AfterDeclarationWithoutEncoding_GoesToTheStart()
    // [SCENARIO] A declaration without encoding: the next write goes where the WriteTo began.
    begin
        Is('first=48 blob=48:ABC<?xml version="1.0" encoding="utf-8"?>\r\n<r />', Cells.Cell('PN', '', 'W'));
    end;

    [Test]
    procedure WriteText_AfterDeclarationWithoutEncodingWithLineFeed_GoesToTheStart()
    // [SCENARIO] The same with a line feed behind the declaration in the source.
    begin
        Is('first=48 blob=48:ABC<?xml version="1.0" encoding="utf-8"?>\r\n<r />', Cells.Cell('LN', '', 'W'));
    end;

    [Test]
    procedure WriteText_AfterDocumentWithoutDeclaration_GoesToTheStart()
    // [SCENARIO] A document without a declaration: the next write goes where the WriteTo began.
    begin
        Is('first=48 blob=48:ABC<?xml version="1.0" encoding="utf-8"?>\r\n<r />', Cells.Cell('N', '', 'W'));
    end;

    [Test]
    procedure WriteText_AfterParsedUsAscii_OverwritesRoot()
    // [SCENARIO] us-ascii declared and parsed, then WriteText.
    begin
        Is('first=48 blob=48:<?xml version="1.0" encoding="us-ascii"?>\r\nABC/>', Cells.Cell('P', 'us-ascii', 'W'));
    end;

    [Test]
    procedure WriteText_AfterUnknownEncodingName_OverwritesRoot()
    // [SCENARIO] A name BC does not know is written as UTF-16; WriteText then overwrites the root.
    begin
        Is('first=90 blob=90:{FF}{FE}' + Cells.W16('<?xml version="1.0" encoding="nope"?>|') + 'ABC{00}' + Cells.W16(' />'), Cells.Cell('P', 'nope', 'W'));
    end;

    [Test]
    procedure WriteText_AfterParsedStandaloneYesWindows1252_OverwritesRoot()
    // [SCENARIO] windows-1252 with standalone="yes".
    begin
        Is('first=69 blob=69:<?xml version="1.0" encoding="windows-1252" standalone="yes"?>\r\nABC/>', Cells.Cell('PY', 'windows-1252', 'W'));
    end;

    [Test]
    procedure WriteText_AfterBuiltStandaloneYesIso88591_OverwritesRoot()
    // [SCENARIO] A built declaration with ISO-8859-1 and standalone yes.
    begin
        Is('first=67 blob=67:<?xml version="1.0" encoding="ISO-8859-1" standalone="yes"?>\r\nABC/>', Cells.Cell('XY', 'ISO-8859-1', 'W'));
    end;

    [Test]
    procedure TwoWriteTexts_AfterParsedWindows1252_Continue()
    // [SCENARIO] Two WriteText calls after the document continue from each other and extend the Blob.
    begin
        Is('first=52 blob=53:<?xml version="1.0" encoding="windows-1252"?>\r\nABCDEF', Cells.Cell('P', 'windows-1252', 'WW'));
    end;

    [Test]
    procedure WriteInteger_AfterParsedWindows1252_OverwritesRoot()
    // [SCENARIO] A binary OutStream.Write(Integer) goes to the same position.
    begin
        Is('first=52 blob=52:<?xml version="1.0" encoding="windows-1252"?>\r\nDCBA>', Cells.Cell('P', 'windows-1252', 'BIN'));
    end;

    [Test]
    procedure WriteText_BeforeAndAfterParsedWindows1252()
    // [SCENARIO] Text written before the document stays; the position counts from the document's start.
    begin
        Is('first=54 blob=54:12<?xml version="1.0" encoding="windows-1252"?>\r\nABC/>', Cells.CellFrom('12', TextEncoding::MSDos, 'P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure WriteText_BeforeAndAfterParsedUtf16_NoByteOrderMark()
    // [SCENARIO] utf-16 behind earlier text has no byte order mark.
    begin
        Is('first=94 blob=94:12' + Cells.W16('<?xml version="1.0" encoding="utf-16"?>|') + 'ABC{00}' + Cells.W16(' />'), Cells.CellFrom('12', TextEncoding::MSDos, 'P', 'utf-16', 'W'));
    end;

    [Test]
    procedure WriteText_OnUtf16Stream_AfterParsedWindows1252()
    // [SCENARIO] The OutStream has TextEncoding::UTF16; the document keeps its own encoding, the later text the stream's.
    begin
        Is('first=52 blob=53:<?xml version="1.0" encoding="windows-1252"?>\r\nA{00}B{00}C{00}', Cells.CellFrom('', TextEncoding::UTF16, 'P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure WriteText_OnUtf16Stream_AfterParsedUtf16()
    // [SCENARIO] utf-16 document on a UTF16 OutStream, then WriteText.
    begin
        Is('first=94 blob=94:{FF}{FE}' + Cells.W16('<?xml version="1.0" encoding="utf-16"?>|') + Cells.W16('ABC/>'), Cells.CellFrom('', TextEncoding::UTF16, 'P', 'utf-16', 'W'));
    end;

    [Test]
    procedure WriteText_OnUtf8Stream_AfterParsedWindows1252()
    // [SCENARIO] The OutStream has TextEncoding::UTF8.
    begin
        Is('first=52 blob=52:<?xml version="1.0" encoding="windows-1252"?>\r\nABC/>', Cells.CellFrom('', TextEncoding::UTF8, 'P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure TwoDocuments_Windows1252ThenWindows1252()
    // [SCENARIO] A second document through the same OutStream starts behind the first declaration.
    begin
        Is('first=52 blob=104:<?xml version="1.0" encoding="windows-1252"?>\r\n<?xml version="1.0" encoding="windows-1252"?>\r\nABCcond />', Cells.CellDoc('P', 'windows-1252', 'P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure TwoDocuments_Utf16ThenUtf16()
    // [SCENARIO] Two utf-16 documents: the second has no byte order mark.
    begin
        Is('first=94 blob=186:{FF}{FE}' + Cells.W16('<?xml version="1.0" encoding="utf-16"?>|<?xml version="1.0" encoding="utf-16"?>|') + 'ABC{00}' + Cells.W16('econd />'), Cells.CellDoc('P', 'utf-16', 'P', 'utf-16', 'W'));
    end;

    [Test]
    procedure TwoDocuments_Utf16ThenWindows1252()
    // [SCENARIO] utf-16 first, windows-1252 second.
    begin
        Is('first=94 blob=141:{FF}{FE}' + Cells.W16('<?xml version="1.0" encoding="utf-16"?>|') + '<?xml version="1.0" encoding="windows-1252"?>\r\nABCcond />', Cells.CellDoc('P', 'utf-16', 'P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure TwoDocuments_Windows1252ThenUtf16()
    // [SCENARIO] windows-1252 first, utf-16 second.
    begin
        Is('first=52 blob=149:<?xml version="1.0" encoding="windows-1252"?>\r\n' + Cells.W16('<?xml version="1.0" encoding="utf-16"?>|') + 'ABC{00}' + Cells.W16('econd />'), Cells.CellDoc('P', 'windows-1252', 'P', 'utf-16', 'W'));
    end;

    [Test]
    procedure TwoDocuments_Windows1252ThenNoDeclaration()
    // [SCENARIO] The second document has no declaration, so the next write goes to its start.
    begin
        Is('first=52 blob=97:<?xml version="1.0" encoding="windows-1252"?>\r\nABCml version="1.0" encoding="utf-8"?>\r\n<second />', Cells.CellDoc('P', 'windows-1252', 'N', '', 'W'));
    end;

    [Test]
    procedure TwoDocuments_NoDeclarationThenWindows1252()
    // [SCENARIO] A document without a declaration leaves the position at 0; the next document writes over it.
    begin
        Is('first=48 blob=58:<?xml version="1.0" encoding="windows-1252"?>\r\n>ABCcond />', Cells.CellDoc('N', '', 'P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure TwoDocuments_BuiltWindows1252Twice()
    // [SCENARIO] Two built documents with a declared encoding.
    begin
        Is('first=66 blob=132:<?xml version="1.0" encoding="windows-1252" standalone=""?>\r\n<?xml version="1.0" encoding="windows-1252" standalone=""?>\r\nABCcond />', Cells.CellDoc('X', 'windows-1252', 'X', 'windows-1252', 'W'));
    end;

    [Test]
    procedure XmlElementWriteTo_AfterParsedWindows1252()
    // [SCENARIO] XmlElement.WriteTo is the next write.
    begin
        Is('first=52 blob=53:<?xml version="1.0" encoding="windows-1252"?>\r\n<zz />', Cells.Cell('P', 'windows-1252', 'EL'));
    end;

    [Test]
    procedure JsonWriteTo_AfterParsedWindows1252()
    // [SCENARIO] JsonObject.WriteTo is the next write.
    begin
        Is('first=52 blob=54:<?xml version="1.0" encoding="windows-1252"?>\r\n{7B}"k":7{7D}', Cells.Cell('P', 'windows-1252', 'JSON'));
    end;

    [Test]
    procedure XmlPortExport_AfterParsedWindows1252()
    // [SCENARIO] An XML XMLport is the next write; behind the position it writes no byte order mark.
    begin
        Is('first=52 blob=215:<?xml version="1.0" encoding="windows-1252"?>\r\n' + PortXml(), Cells.Cell('P', 'windows-1252', 'PORT'));
    end;

    [Test]
    procedure TextXmlPortExport_AfterParsedWindows1252()
    // [SCENARIO] A variable text XMLport is the next write.
    begin
        Is('first=52 blob=52:<?xml version="1.0" encoding="windows-1252"?>\r\n"q"/>', Cells.Cell('P', 'windows-1252', 'PORTTXT'));
    end;

    [Test]
    procedure QuerySaveAsXml_AfterParsedWindows1252()
    // [SCENARIO] Query.SaveAsXml is the next write.
    begin
        Is('first=52 blob=917:<?xml version="1.0" encoding="windows-1252"?>\r\n' + Cells.QueryXml(), Cells.Cell('P', 'windows-1252', 'QXML'));
    end;

    [Test]
    procedure QuerySaveAsCsv_AfterParsedWindows1252_Raises()
    // [SCENARIO] Query.SaveAsCsv behind the document raises.
    var
        Result: Text;
    begin
        asserterror Result := Cells.Cell('P', 'windows-1252', 'QCSV');
        Is('The query output cannot be saved. The following error occurred: Missing or invalid argument: Positions', GetLastErrorText());
    end;

    [Test]
    procedure CopyStream_AfterParsedWindows1252()
    // [SCENARIO] CopyStream is the next write.
    begin
        Is('first=52 blob=53:<?xml version="1.0" encoding="windows-1252"?>\r\nABCDEF', Cells.Cell('P', 'windows-1252', 'COPY'));
    end;

    [Test]
    procedure XmlPortExport_AfterParsedUtf16()
    // [SCENARIO] An XML XMLport behind a utf-16 document.
    begin
        Is('first=94 blob=252:{FF}{FE}' + Cells.W16('<?xml version="1.0" encoding="utf-16"?>|') + PortXml(), Cells.Cell('P', 'utf-16', 'PORT'));
    end;

    [Test]
    procedure XmlPortExport_AfterTextOnly_NoByteOrderMark()
    // [SCENARIO] Control without XmlDocument: an XMLport behind two bytes of text.
    begin
        Is('first=2 blob=170:12' + PortXml(), Cells.CellFrom('12', TextEncoding::MSDos, '', '', 'PORT'));
    end;

    [Test]
    procedure QuerySaveAsXml_AfterParsedUtf16()
    // [SCENARIO] Query.SaveAsXml behind a utf-16 document.
    begin
        Is('first=94 blob=954:{FF}{FE}' + Cells.W16('<?xml version="1.0" encoding="utf-16"?>|') + Cells.QueryXml(), Cells.Cell('P', 'utf-16', 'QXML'));
    end;

    [Test]
    procedure QuerySaveAsXml_AfterTextOnly()
    // [SCENARIO] Control without XmlDocument: Query.SaveAsXml behind two bytes of text.
    begin
        Is('first=2 blob=872:12' + Cells.QueryXml(), Cells.CellFrom('12', TextEncoding::MSDos, '', '', 'QXML'));
    end;

    [Test]
    procedure SecondOutStreamOpenedBefore_WritesFromTheStart()
    // [SCENARIO] A second OutStream opened before the document writes from the start; the first one keeps its position.
    begin
        Is('first=52 blob=52:ABCml version="1.0" encoding="windows-1252"?>\r\nxyz/>', Cells.CellTwoStreams(false, 'P', 'windows-1252'));
    end;

    [Test]
    procedure SecondOutStreamOpenedAfter_WritesFromTheStart()
    // [SCENARIO] The same with the second OutStream opened after the document.
    begin
        Is('first=52 blob=52:ABCml version="1.0" encoding="windows-1252"?>\r\nxyz/>', Cells.CellTwoStreams(true, 'P', 'windows-1252'));
    end;

    [Test]
    procedure BlobReplacedByLongerContent_Windows1252()
    // [SCENARIO] The Blob field is assigned a longer value; the next write keeps the position.
    begin
        Is('first=52 a=60:' + Os(47) + 'ABC' + Os(10) + ' other=60:' + Os(60), Cells.CellReplaced('P', 'windows-1252', Os(60), 'W'));
    end;

    [Test]
    procedure BlobReplacedByLongerContent_Utf16()
    // [SCENARIO] The position is behind the content's end, so the old declaration bytes stay between.
    begin
        Is('first=94 a=87:' + Os(60) + '"{00}u{00}t{00}f{00}-{00}1{00}6{00}"{00}?{00}>{00}\r{00}\n{00}ABC other=60:' + Os(60), Cells.CellReplaced('P', 'utf-16', Os(60), 'W'));
    end;

    [Test]
    procedure BlobReplacedByShorterContent_Windows1252()
    // [SCENARIO] The Blob field is assigned a shorter value.
    begin
        Is('first=52 a=50:' + Os(10) + 'ion="1.0" encoding="windows-1252"?>\r\nABC other=10:' + Os(10), Cells.CellReplaced('P', 'windows-1252', Os(10), 'W'));
    end;

    [Test]
    procedure BlobReplacedByLongerContent_TextOnly()
    // [SCENARIO] Control without XmlDocument: the Blob field is assigned between two WriteText calls.
    begin
        Is('first=2 a=60:ooABC' + Os(55) + ' other=60:' + Os(60), Cells.CellReplaced('', '', Os(60), 'W'));
    end;

    local procedure Is(Expected: Text; Actual: Text)
    begin
        Assert.AreEqual(Expected, Actual, 'BC 28.5 wrote these bytes');
    end;

    local procedure PortXml(): Text
    begin
        exit(Cells.W16('<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<port>|   <v>q</v>|</port>'));
    end;

    local procedure Os(Length: Integer): Text
    begin
        exit(PadStr('', Length, 'o'));
    end;
}
