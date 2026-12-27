// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-outstream-method
// Scope: in-scope
// Fixtures used: XmlWriteToPositionObjects.al; System Application codeunit "Temp Blob".
// Probe (al-runner issue 10603): XmlDocument.WriteTo(OutStream) over a Temp Blob that already holds bytes, through an XmlNode and with
//   XmlWriteOptions. Measured on BC 28.5. The declaration goes to the stream's position; when it names an encoding, the root element
//   goes to the end of the old content or right behind the declaration, whichever is later, and the next write goes there.
//   Old bytes between them stay. The notation of the results is described in XmlWriteToPositionObjects.al.
// BC versions: 27, 28, 29

codeunit 96752 "XWP Old Bytes Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cells: Codeunit "XWP Cells";

    [Test]
    procedure Old20_Windows1252_WriteText()
    // [SCENARIO] Fewer old bytes than the declaration.
    begin
        Is(F(52, 52) + D('windows-1252') + NL() + 'ABC/>', Cells.Over(20, '', 'P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure Old46_Windows1252_WriteText()
    // [SCENARIO] Old bytes end one byte before the declaration's end.
    begin
        Is(F(52, 52) + D('windows-1252') + NL() + 'ABC/>', Cells.Over(46, '', 'P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure Old47_Windows1252_WriteText()
    // [SCENARIO] Old bytes end at the declaration's end.
    begin
        Is(F(52, 52) + D('windows-1252') + NL() + 'ABC/>', Cells.Over(47, '', 'P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure Old48_Windows1252_WriteText()
    // [SCENARIO] One old byte behind the declaration.
    begin
        Is(F(53, 53) + D('windows-1252') + NL() + 'hABC/>', Cells.Over(48, '', 'P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure Old60_Windows1252_WriteText()
    // [SCENARIO] 60 old bytes.
    begin
        Is(F(65, 65) + D('windows-1252') + NL() + 'hijabcdefghijABC/>', Cells.Over(60, '', 'P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure Old200_Windows1252_WriteText()
    // [SCENARIO] 200 old bytes.
    begin
        Is(F(205, 205) + D('windows-1252') + NL() + 'hij' + O(150) + 'ABC/>', Cells.Over(200, '', 'P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure Old20_Utf8_WriteText()
    // [SCENARIO] utf-8 over fewer bytes than the declaration.
    begin
        Is(F(48, 48) + B() + D('utf-8') + NL() + 'ABC/>', Cells.Over(20, '', 'P', 'utf-8', 'W'));
    end;

    [Test]
    procedure Old44_Utf8_WriteText()
    // [SCENARIO] utf-8, one old byte behind the declaration.
    begin
        Is(F(49, 49) + B() + D('utf-8') + NL() + 'dABC/>', Cells.Over(44, '', 'P', 'utf-8', 'W'));
    end;

    [Test]
    procedure Old60_Utf8_WriteText()
    // [SCENARIO] utf-8 over 60 bytes.
    begin
        Is(F(65, 65) + B() + D('utf-8') + NL() + 'defghijabcdefghijABC/>', Cells.Over(60, '', 'P', 'utf-8', 'W'));
    end;

    [Test]
    procedure Old200_Utf8_WriteText()
    // [SCENARIO] utf-8 over 200 bytes.
    begin
        Is(F(205, 205) + B() + D('utf-8') + NL() + 'defghij' + O(150) + 'ABC/>', Cells.Over(200, '', 'P', 'utf-8', 'W'));
    end;

    [Test]
    procedure Old60_Utf16_WriteText()
    // [SCENARIO] utf-16 over fewer bytes than the declaration.
    begin
        Is(F(94, 94) + Head16('') + 'AB' + W('C />'), Cells.Over(60, '', 'P', 'utf-16', 'W'));
    end;

    [Test]
    procedure Old85_Utf16_WriteText()
    // [SCENARIO] utf-16, one old byte behind the declaration.
    begin
        Is(F(95, 95) + Head16('') + 'eAB' + W('C />'), Cells.Over(85, '', 'P', 'utf-16', 'W'));
    end;

    [Test]
    procedure Old86_Utf16_WriteText()
    // [SCENARIO] utf-16, two old bytes behind the declaration.
    begin
        Is(F(96, 96) + Head16('') + 'efAB' + W('C />'), Cells.Over(86, '', 'P', 'utf-16', 'W'));
    end;

    [Test]
    procedure Old200_Utf16_WriteText()
    // [SCENARIO] utf-16 over 200 bytes.
    begin
        Is(F(210, 210) + Head16('') + 'efghij' + O(110) + 'AB' + W('C />'), Cells.Over(200, '', 'P', 'utf-16', 'W'));
    end;

    [Test]
    procedure Old60_BuiltUtf8_WriteText()
    // [SCENARIO] A built utf-8 declaration over 60 bytes.
    begin
        Is(F(65, 65) + B() + DS('utf-8', '') + NL() + 'hijABC/>', Cells.Over(60, '', 'X', 'utf-8', 'W'));
    end;

    [Test]
    procedure Old200_BuiltUtf8_WriteText()
    // [SCENARIO] A built utf-8 declaration over 200 bytes.
    begin
        Is(F(205, 205) + B() + DS('utf-8', '') + NL() + 'hij' + O(140) + 'ABC/>', Cells.Over(200, '', 'X', 'utf-8', 'W'));
    end;

    [Test]
    procedure Old200_BuiltIso88591_WriteText()
    // [SCENARIO] A built iso-8859-1 declaration over 200 bytes.
    begin
        Is(F(205, 205) + DS('iso-8859-1', '') + NL() + 'j' + O(140) + 'ABC/>', Cells.Over(200, '', 'X', 'iso-8859-1', 'W'));
    end;

    [Test]
    procedure Old200_Iso88591_WriteText()
    // [SCENARIO] A parsed iso-8859-1 document over 200 bytes.
    begin
        Is(F(205, 205) + D('iso-8859-1') + NL() + 'fghij' + O(150) + 'ABC/>', Cells.Over(200, '', 'P', 'iso-8859-1', 'W'));
    end;

    [Test]
    procedure Old200_BuiltUtf16_WriteText()
    // [SCENARIO] A built utf-16 declaration over 200 bytes.
    begin
        Is(F(210, 210) + '{FF}{FE}' + W(DS('utf-16', '') + '|') + 'cdefghij' + O(80) + 'AB' + W('C />'), Cells.Over(200, '', 'X', 'utf-16', 'W'));
    end;

    [Test]
    procedure Old200_LineFeedWindows1252_WriteText()
    // [SCENARIO] Line feed behind the declaration in the source.
    begin
        Is(F(207, 207) + D('windows-1252') + NL() + 'hij' + O(150) + 'ABCr />', Cells.Over(200, '', 'L', 'windows-1252', 'W'));
    end;

    [Test]
    procedure Old200_LineFeedUtf8_WriteText()
    // [SCENARIO] utf-8 with a line feed behind the declaration.
    begin
        Is(F(207, 207) + B() + D('utf-8') + NL() + 'defghij' + O(150) + 'ABCr />', Cells.Over(200, '', 'L', 'utf-8', 'W'));
    end;

    [Test]
    procedure Old200_StandaloneYes_WriteText()
    // [SCENARIO] windows-1252 with standalone yes.
    begin
        Is(F(205, 205) + DS('windows-1252', 'yes') + NL() + 'efghij' + O(130) + 'ABC/>', Cells.Over(200, '', 'PY', 'windows-1252', 'W'));
    end;

    [Test]
    procedure Old200_DeclarationWithoutEncoding_WriteText()
    // [SCENARIO] No encoding named: the document is contiguous and the stream stays at its start.
    begin
        Is(F(200, 200) + 'ABC' + D('utf-8') + NL() + '<r />ij' + O(150), Cells.Over(200, '', 'PN', '', 'W'));
    end;

    [Test]
    procedure Old200_NoDeclaration_WriteText()
    // [SCENARIO] No declaration over 200 bytes.
    begin
        Is(F(200, 200) + 'ABC' + D('utf-8') + NL() + '<r />ij' + O(150), Cells.Over(200, '', 'N', '', 'W'));
    end;

    [Test]
    procedure Old200_XmlElement_WriteText()
    // [SCENARIO] XmlElement.WriteTo over 200 bytes.
    begin
        Is(F(200, 200) + 'ABC<r />ij' + O(190), Cells.Over(200, '', 'E', '', 'W'));
    end;

    [Test]
    procedure Old400_Utf32_WriteText()
    // [SCENARIO] utf-32 over 400 bytes.
    begin
        Is(F(420, 420) + '{FF}{FE}{00}{00}' + Cells.W32(D('utf-32') + '|') + 'ij' + O(230) + 'ABC{00}' + Cells.W32('r />'), Cells.Over(400, '', 'P', 'utf-32', 'W'));
    end;

    [Test]
    procedure Old200_Windows1252_NoLaterWrite()
    // [SCENARIO] Only the document.
    begin
        Is(F(205, 205) + D('windows-1252') + NL() + 'hij' + O(150) + '<r />', Cells.Over(200, '', 'P', 'windows-1252', ''));
    end;

    [Test]
    procedure Old200_Utf8_NoLaterWrite()
    // [SCENARIO] Only the utf-8 document.
    begin
        Is(F(205, 205) + B() + D('utf-8') + NL() + 'defghij' + O(150) + '<r />', Cells.Over(200, '', 'P', 'utf-8', ''));
    end;

    [Test]
    procedure Old200_Utf16_NoLaterWrite()
    // [SCENARIO] Only the utf-16 document.
    begin
        Is(F(210, 210) + Head16('') + 'efghij' + O(110) + W('<r />'), Cells.Over(200, '', 'P', 'utf-16', ''));
    end;

    [Test]
    procedure Old200_Windows1252_JsonWriteTo()
    // [SCENARIO] JsonObject.WriteTo is the next write.
    begin
        Is(F(205, 207) + D('windows-1252') + NL() + 'hij' + O(150) + '{7B}"k":7{7D}', Cells.Over(200, '', 'P', 'windows-1252', 'JSON'));
    end;

    [Test]
    procedure Old200_Windows1252_CopyStream()
    // [SCENARIO] CopyStream is the next write.
    begin
        Is(F(205, 206) + D('windows-1252') + NL() + 'hij' + O(150) + 'ABCDEF', Cells.Over(200, '', 'P', 'windows-1252', 'COPY'));
    end;

    [Test]
    procedure Old200_AfterText_Windows1252()
    // [SCENARIO] Text written through the same OutStream before the document.
    begin
        Is(F(205, 205) + '12345' + D('windows-1252') + NL() + 'cdefghij' + O(140) + 'ABC/>', Cells.Over(200, '12345', 'P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure Old200_AfterText_Utf8_NoByteOrderMark()
    // [SCENARIO] utf-8 behind text has no byte order mark.
    begin
        Is(F(205, 205) + '12345' + D('utf-8') + NL() + 'fghij' + O(150) + 'ABC/>', Cells.Over(200, '12345', 'P', 'utf-8', 'W'));
    end;

    [Test]
    procedure Old200_AfterText_Utf16()
    // [SCENARIO] utf-16 behind text over 200 bytes.
    begin
        Is(F(210, 210) + '12345' + W(D('utf-16') + '|') + 'hij' + O(110) + 'AB' + W('C />'), Cells.Over(200, '12345', 'P', 'utf-16', 'W'));
    end;

    [Test]
    procedure Old200_AfterText_BuiltUtf8()
    // [SCENARIO] A built utf-8 declaration behind text.
    begin
        Is(F(205, 205) + '12345' + DS('utf-8', '') + NL() + 'j' + O(140) + 'ABC/>', Cells.Over(200, '12345', 'X', 'utf-8', 'W'));
    end;

    [Test]
    procedure Old200_AfterText_NoDeclaration()
    // [SCENARIO] No declaration behind text.
    begin
        Is(F(200, 200) + '12345ABCml version="1.0" encoding="utf-8"?>\r\n<r />' + O(150), Cells.Over(200, '12345', 'N', '', 'W'));
    end;

    [Test]
    procedure Old60_LongRoot_Windows1252()
    // [SCENARIO] A root element longer than the old content.
    begin
        Is(F(124, 124) + D('windows-1252') + NL() + 'hijabcdefghijABCcdefghij' + O(50) + ' />', Cells.OverRoot(60, '', 'P', 'windows-1252', O(60), 'W'));
    end;

    [Test]
    procedure Old60_LongRoot_Utf8()
    // [SCENARIO] A long root element in utf-8.
    begin
        Is(F(124, 124) + B() + D('utf-8') + NL() + 'defghijabcdefghijABCcdefghij' + O(50) + ' />', Cells.OverRoot(60, '', 'P', 'utf-8', O(60), 'W'));
    end;

    [Test]
    procedure Old200_OtherStreamOpenedFirst_Windows1252()
    // [SCENARIO] The old bytes come through an OutStream that was opened before this one.
    begin
        Is(F(205, 205) + D('windows-1252') + NL() + 'hij' + O(150) + 'ABC/>', Cells.OverOpenBefore(200, 'P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure Old200_OtherStreamOpenedFirst_Utf8()
    // [SCENARIO] The same in utf-8.
    begin
        Is(F(205, 205) + B() + D('utf-8') + NL() + 'defghij' + O(150) + 'ABC/>', Cells.OverOpenBefore(200, 'P', 'utf-8', 'W'));
    end;

    [Test]
    procedure NoDeclarationThenUtf8()
    // [SCENARIO] The second document writes over the first.
    begin
        Is(F(48, 58) + B() + D('utf-8') + NL() + '<r />ABCcond />', Cells.Two(0, 'N', '', 'r', 'P', 'utf-8', 'W'));
    end;

    [Test]
    procedure NoDeclarationThenUtf16()
    // [SCENARIO] A utf-16 second document.
    begin
        Is(F(48, 104) + Head16('') + 'AB' + W('Cecond />'), Cells.Two(0, 'N', '', 'r', 'P', 'utf-16', 'W'));
    end;

    [Test]
    procedure NoDeclarationThenIso88591()
    // [SCENARIO] An iso-8859-1 second document.
    begin
        Is(F(48, 58) + D('iso-8859-1') + NL() + ' />ABCcond />', Cells.Two(0, 'N', '', 'r', 'P', 'iso-8859-1', 'W'));
    end;

    [Test]
    procedure LongNoDeclarationThenWindows1252()
    // [SCENARIO] A longer first document without a declaration.
    begin
        Is(F(107, 117) + D('windows-1252') + NL() + 'defghij' + O(50) + ' />ABCcond />', Cells.Two(0, 'N', '', O(60), 'P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure LongNoDeclarationThenUtf8()
    // [SCENARIO] A utf-8 second document over a longer first one.
    begin
        Is(F(107, 117) + B() + D('utf-8') + NL() + '<' + O(60) + ' />ABCcond />', Cells.Two(0, 'N', '', O(60), 'P', 'utf-8', 'W'));
    end;

    [Test]
    procedure LongNoDeclarationThenUtf16()
    // [SCENARIO] A utf-16 second document over a longer first one.
    begin
        Is(F(107, 127) + Head16('') + O(20) + ' />AB' + W('Cecond />'), Cells.Two(0, 'N', '', O(60), 'P', 'utf-16', 'W'));
    end;

    [Test]
    procedure LongNoDeclarationThenBuiltUtf8()
    // [SCENARIO] A built utf-8 second document.
    begin
        Is(F(107, 117) + B() + DS('utf-8', '') + NL() + 'defghij' + O(40) + ' />ABCcond />', Cells.Two(0, 'N', '', O(60), 'X', 'utf-8', 'W'));
    end;

    [Test]
    procedure LongWindows1252ThenNoDeclaration()
    // [SCENARIO] The second document has no declaration.
    begin
        Is(F(111, 111) + D('windows-1252') + NL() + 'ABCml version="1.0" encoding="utf-8"?>\r\n<second />jabcdefghij />', Cells.Two(0, 'P', 'windows-1252', O(60), 'N', '', 'W'));
    end;

    [Test]
    procedure Old200_TwoDocuments_Windows1252Windows1252()
    // [SCENARIO] Two documents over 200 bytes.
    begin
        Is(F(205, 257) + D('windows-1252') + NL() + 'hij' + O(150) + D('windows-1252') + NL() + 'ABCcond />', Cells.Two(200, 'P', 'windows-1252', 'r', 'P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure Old200_TwoDocuments_Windows1252Utf8()
    // [SCENARIO] A utf-8 second document behind the content.
    begin
        Is(F(205, 250) + D('windows-1252') + NL() + 'hij' + O(150) + D('utf-8') + NL() + 'ABCcond />', Cells.Two(200, 'P', 'windows-1252', 'r', 'P', 'utf-8', 'W'));
    end;

    [Test]
    procedure Old200_TwoDocuments_Windows1252NoDeclaration()
    // [SCENARIO] A second document without a declaration.
    begin
        Is(F(205, 250) + D('windows-1252') + NL() + 'hij' + O(150) + 'ABCml version="1.0" encoding="utf-8"?>\r\n<second />', Cells.Two(200, 'P', 'windows-1252', 'r', 'N', '', 'W'));
    end;

    [Test]
    procedure Old200_TwoDocuments_Windows1252XmlElement()
    // [SCENARIO] An XmlElement as the second write.
    begin
        Is(F(205, 210) + D('windows-1252') + NL() + 'hij' + O(150) + 'ABCcond />', Cells.Two(200, 'P', 'windows-1252', 'r', 'E', '', 'W'));
    end;

    [Test]
    procedure Old200_TwoDocuments_Utf8Utf8()
    // [SCENARIO] Two utf-8 documents over 200 bytes.
    begin
        Is(F(205, 250) + B() + D('utf-8') + NL() + 'defghij' + O(150) + D('utf-8') + NL() + 'ABCcond />', Cells.Two(200, 'P', 'utf-8', 'r', 'P', 'utf-8', 'W'));
    end;

    [Test]
    procedure XmlNode_Windows1252()
    // [SCENARIO] XmlNode.WriteTo of a document.
    begin
        Is(F(52, 52) + D('windows-1252') + NL() + 'ABC/>', Cells.Over(0, '', 'nP', 'windows-1252', 'W'));
    end;

    [Test]
    procedure XmlNode_Utf8()
    // [SCENARIO] Through an XmlNode, utf-8.
    begin
        Is(F(48, 48) + B() + D('utf-8') + NL() + 'ABC/>', Cells.Over(0, '', 'nP', 'utf-8', 'W'));
    end;

    [Test]
    procedure XmlNode_Utf16()
    // [SCENARIO] Through an XmlNode, utf-16.
    begin
        Is(F(94, 94) + Head16('') + 'AB' + W('C />'), Cells.Over(0, '', 'nP', 'utf-16', 'W'));
    end;

    [Test]
    procedure XmlNode_BuiltIso88591()
    // [SCENARIO] Through an XmlNode, built iso-8859-1.
    begin
        Is(F(64, 64) + DS('iso-8859-1', '') + NL() + 'ABC/>', Cells.Over(0, '', 'nX', 'iso-8859-1', 'W'));
    end;

    [Test]
    procedure XmlNode_BuiltUtf8()
    // [SCENARIO] Through an XmlNode, built utf-8.
    begin
        Is(F(62, 62) + B() + DS('utf-8', '') + NL() + 'ABC/>', Cells.Over(0, '', 'nX', 'utf-8', 'W'));
    end;

    [Test]
    procedure XmlNode_NoDeclaration()
    // [SCENARIO] Through an XmlNode, no declaration.
    begin
        Is(F(48, 48) + 'ABC' + D('utf-8') + NL() + '<r />', Cells.Over(0, '', 'nN', '', 'W'));
    end;

    [Test]
    procedure Old200_XmlNode_Windows1252()
    // [SCENARIO] Through an XmlNode over 200 bytes.
    begin
        Is(F(205, 205) + D('windows-1252') + NL() + 'hij' + O(150) + 'ABC/>', Cells.Over(200, '', 'nP', 'windows-1252', 'W'));
    end;

    [Test]
    procedure ThenXmlNode_Windows1252()
    // [SCENARIO] The second document through an XmlNode.
    begin
        Is(F(52, 104) + D('windows-1252') + NL() + D('windows-1252') + NL() + 'ABCcond />', Cells.Two(0, 'P', 'windows-1252', 'r', 'nP', 'windows-1252', 'W'));
    end;

    [Test]
    procedure ThenXmlNode_NoDeclaration()
    // [SCENARIO] The second, without a declaration, through an XmlNode.
    begin
        Is(F(52, 97) + D('windows-1252') + NL() + 'ABCml version="1.0" encoding="utf-8"?>\r\n<second />', Cells.Two(0, 'P', 'windows-1252', 'r', 'nN', '', 'W'));
    end;

    [Test]
    procedure ThenXmlNode_XmlElement()
    // [SCENARIO] An XmlElement through an XmlNode as the second write.
    begin
        Is(F(52, 57) + D('windows-1252') + NL() + 'ABCcond />', Cells.Two(0, 'P', 'windows-1252', 'r', 'nE', '', 'W'));
    end;

    // XmlWriteOptions with PreserveWhitespace(false): o. With PreserveWhitespace(true): p. No line end behind the declaration.

    [Test]
    procedure PreserveFalse_Windows1252()
    // [SCENARIO] PreserveWhitespace(false), windows-1252.
    begin
        Is(F(50, 50) + D('windows-1252') + 'ABC/>', Cells.Over(0, '', 'oP', 'windows-1252', 'W'));
    end;

    [Test]
    procedure PreserveFalse_Utf8()
    // [SCENARIO] PreserveWhitespace(false), utf-8.
    begin
        Is(F(46, 46) + B() + D('utf-8') + 'ABC/>', Cells.Over(0, '', 'oP', 'utf-8', 'W'));
    end;

    [Test]
    procedure PreserveFalse_Utf16()
    // [SCENARIO] PreserveWhitespace(false), utf-16.
    begin
        Is(F(90, 90) + '{FF}{FE}' + W(D('utf-16')) + 'AB' + W('C />'), Cells.Over(0, '', 'oP', 'utf-16', 'W'));
    end;

    [Test]
    procedure PreserveFalse_BuiltIso88591()
    // [SCENARIO] PreserveWhitespace(false), built iso-8859-1.
    begin
        Is(F(62, 62) + DS('iso-8859-1', '') + 'ABC/>', Cells.Over(0, '', 'oX', 'iso-8859-1', 'W'));
    end;

    [Test]
    procedure PreserveFalse_BuiltUtf8()
    // [SCENARIO] PreserveWhitespace(false), built utf-8.
    begin
        Is(F(60, 60) + B() + DS('utf-8', '') + 'ABC/>', Cells.Over(0, '', 'oX', 'utf-8', 'W'));
    end;

    [Test]
    procedure PreserveFalse_NoDeclaration()
    // [SCENARIO] PreserveWhitespace(false), no declaration.
    begin
        Is(F(46, 46) + 'ABC' + D('utf-8') + '<r />', Cells.Over(0, '', 'oN', '', 'W'));
    end;

    [Test]
    procedure Old200_PreserveFalse_Windows1252()
    // [SCENARIO] PreserveWhitespace(false) over 200 bytes.
    begin
        Is(F(205, 205) + D('windows-1252') + 'fghij' + O(150) + 'ABC/>', Cells.Over(200, '', 'oP', 'windows-1252', 'W'));
    end;

    [Test]
    procedure ThenPreserveFalse_Windows1252()
    // [SCENARIO] A second document with PreserveWhitespace(false).
    begin
        Is(F(52, 102) + D('windows-1252') + NL() + D('windows-1252') + 'ABCcond />', Cells.Two(0, 'P', 'windows-1252', 'r', 'oP', 'windows-1252', 'W'));
    end;

    [Test]
    procedure ThenPreserveFalse_NoDeclaration()
    // [SCENARIO] A second document without a declaration, PreserveWhitespace(false).
    begin
        Is(F(52, 95) + D('windows-1252') + NL() + 'ABCml version="1.0" encoding="utf-8"?><second />', Cells.Two(0, 'P', 'windows-1252', 'r', 'oN', '', 'W'));
    end;

    [Test]
    procedure ThenPreserveFalse_XmlElement()
    // [SCENARIO] An XmlElement with PreserveWhitespace(false) as the second write.
    begin
        Is(F(52, 57) + D('windows-1252') + NL() + 'ABCcond />', Cells.Two(0, 'P', 'windows-1252', 'r', 'oE', '', 'W'));
    end;

    [Test]
    procedure PreserveTrue_Windows1252()
    // [SCENARIO] PreserveWhitespace(true), windows-1252.
    begin
        Is(F(50, 50) + D('windows-1252') + 'ABC/>', Cells.Over(0, '', 'pP', 'windows-1252', 'W'));
    end;

    [Test]
    procedure PreserveTrue_Utf8()
    // [SCENARIO] PreserveWhitespace(true), utf-8.
    begin
        Is(F(46, 46) + B() + D('utf-8') + 'ABC/>', Cells.Over(0, '', 'pP', 'utf-8', 'W'));
    end;

    [Test]
    procedure PreserveTrue_Utf16()
    // [SCENARIO] PreserveWhitespace(true), utf-16.
    begin
        Is(F(90, 90) + '{FF}{FE}' + W(D('utf-16')) + 'AB' + W('C />'), Cells.Over(0, '', 'pP', 'utf-16', 'W'));
    end;

    [Test]
    procedure PreserveTrue_BuiltIso88591()
    // [SCENARIO] PreserveWhitespace(true), built iso-8859-1.
    begin
        Is(F(62, 62) + DS('iso-8859-1', '') + 'ABC/>', Cells.Over(0, '', 'pX', 'iso-8859-1', 'W'));
    end;

    [Test]
    procedure PreserveTrue_BuiltUtf8()
    // [SCENARIO] PreserveWhitespace(true), built utf-8.
    begin
        Is(F(60, 60) + B() + DS('utf-8', '') + 'ABC/>', Cells.Over(0, '', 'pX', 'utf-8', 'W'));
    end;

    [Test]
    procedure PreserveTrue_NoDeclaration()
    // [SCENARIO] PreserveWhitespace(true), no declaration.
    begin
        Is(F(46, 46) + 'ABC' + D('utf-8') + '<r />', Cells.Over(0, '', 'pN', '', 'W'));
    end;

    [Test]
    procedure Old200_PreserveTrue_Windows1252()
    // [SCENARIO] PreserveWhitespace(true) over 200 bytes.
    begin
        Is(F(205, 205) + D('windows-1252') + 'fghij' + O(150) + 'ABC/>', Cells.Over(200, '', 'pP', 'windows-1252', 'W'));
    end;

    [Test]
    procedure ThenPreserveTrue_Windows1252()
    // [SCENARIO] A second document with PreserveWhitespace(true).
    begin
        Is(F(52, 102) + D('windows-1252') + NL() + D('windows-1252') + 'ABCcond />', Cells.Two(0, 'P', 'windows-1252', 'r', 'pP', 'windows-1252', 'W'));
    end;

    [Test]
    procedure ThenPreserveTrue_NoDeclaration()
    // [SCENARIO] A second document without a declaration, PreserveWhitespace(true).
    begin
        Is(F(52, 95) + D('windows-1252') + NL() + 'ABCml version="1.0" encoding="utf-8"?><second />', Cells.Two(0, 'P', 'windows-1252', 'r', 'pN', '', 'W'));
    end;

    [Test]
    procedure ThenPreserveTrue_XmlElement()
    // [SCENARIO] An XmlElement with PreserveWhitespace(true) as the second write.
    begin
        Is(F(52, 57) + D('windows-1252') + NL() + 'ABCcond />', Cells.Two(0, 'P', 'windows-1252', 'r', 'pE', '', 'W'));
    end;

    local procedure Is(Expected: Text; Actual: Text)
    begin
        Assert.AreEqual(Expected, Actual, 'BC 28.5 wrote these bytes');
    end;

    local procedure F(First: Integer; Length: Integer): Text
    begin
        exit(StrSubstNo('first=%1 blob=%2:', First, Length));
    end;

    local procedure D(Encoding: Text): Text
    begin
        exit('<?xml version="1.0" encoding="' + Encoding + '"?>');
    end;

    local procedure DS(Encoding: Text; Standalone: Text): Text
    begin
        exit('<?xml version="1.0" encoding="' + Encoding + '" standalone="' + Standalone + '"?>');
    end;

    local procedure B(): Text
    begin
        exit('{EF}{BB}{BF}');
    end;

    local procedure NL(): Text
    begin
        exit('\r\n');
    end;

    local procedure O(Length: Integer): Text
    begin
        exit(Cells.Old(Length));
    end;

    local procedure W(Value: Text): Text
    begin
        exit(Cells.W16(Value));
    end;

    // The byte order mark, the utf-16 declaration and its CR LF.
    local procedure Head16(Standalone: Text): Text
    begin
        exit('{FF}{FE}' + W(D('utf-16') + '|') + Standalone);
    end;
}
