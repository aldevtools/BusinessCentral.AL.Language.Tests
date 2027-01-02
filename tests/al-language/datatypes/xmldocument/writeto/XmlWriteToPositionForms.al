// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-outstream-method
// Scope: in-scope
// Fixtures used: XmlWriteToPositionObjects.al; System Application codeunit "Temp Blob".
// Probe (al-runner issue 10603): the same position rule for other documents and other XmlWriteOptions. Measured on BC 28.5.
//   The line end behind the declaration is there exactly when the writer indents (no options, options never set, and
//   PreserveWhitespace(true) then (false)). The notation of the results is described in XmlWriteToPositionObjects.al.
// BC versions: 27, 28, 29

codeunit 96753 "XWP Forms Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cells: Codeunit "XWP Cells";

    [Test]
    procedure PreserveFalse_DeclarationWithoutEncoding()
    // [SCENARIO] PreserveWhitespace(false), declaration without encoding.
    begin
        Is(46, 'ABC' + D('utf-8') + '<r />', Over0('oPN', ''));
    end;

    [Test]
    procedure PreserveFalse_DeclarationWithoutEncodingLineFeed()
    // [SCENARIO] The same with a line feed in the source.
    begin
        Is(48, 'ABC' + D('utf-8') + NL() + '<r />', Over0('oLN', ''));
    end;

    [Test]
    procedure PreserveFalse_LineFeedWindows1252()
    // [SCENARIO] PreserveWhitespace(false), line feed in the source.
    begin
        Is(52, D('windows-1252') + 'ABCr />', Over0('oL', 'windows-1252'));
    end;

    [Test]
    procedure PreserveFalse_LineFeedUtf8()
    // [SCENARIO] The same in utf-8.
    begin
        Is(48, B() + D('utf-8') + 'ABCr />', Over0('oL', 'utf-8'));
    end;

    [Test]
    procedure PreserveFalse_StandaloneYes()
    // [SCENARIO] PreserveWhitespace(false), parsed standalone yes.
    begin
        Is(67, DS('windows-1252', 'yes') + 'ABC/>', Over0('oPY', 'windows-1252'));
    end;

    [Test]
    procedure PreserveFalse_BuiltStandaloneYes()
    // [SCENARIO] PreserveWhitespace(false), built standalone yes.
    begin
        Is(65, DS('iso-8859-1', 'yes') + 'ABC/>', Over0('oXY', 'iso-8859-1'));
    end;

    [Test]
    procedure PreserveTrue_DeclarationWithoutEncoding()
    // [SCENARIO] PreserveWhitespace(true), declaration without encoding.
    begin
        Is(46, 'ABC' + D('utf-8') + '<r />', Over0('pPN', ''));
    end;

    [Test]
    procedure PreserveTrue_DeclarationWithoutEncodingLineFeed()
    // [SCENARIO] The same with a line feed in the source.
    begin
        Is(48, 'ABC' + D('utf-8') + NL() + '<r />', Over0('pLN', ''));
    end;

    [Test]
    procedure PreserveTrue_LineFeedWindows1252()
    // [SCENARIO] PreserveWhitespace(true), line feed in the source.
    begin
        Is(52, D('windows-1252') + 'ABCr />', Over0('pL', 'windows-1252'));
    end;

    [Test]
    procedure PreserveTrue_LineFeedUtf8()
    // [SCENARIO] The same in utf-8.
    begin
        Is(48, B() + D('utf-8') + 'ABCr />', Over0('pL', 'utf-8'));
    end;

    [Test]
    procedure PreserveTrue_StandaloneYes()
    // [SCENARIO] PreserveWhitespace(true), parsed standalone yes.
    begin
        Is(67, DS('windows-1252', 'yes') + 'ABC/>', Over0('pPY', 'windows-1252'));
    end;

    [Test]
    procedure PreserveTrue_BuiltStandaloneYes()
    // [SCENARIO] PreserveWhitespace(true), built standalone yes.
    begin
        Is(65, DS('iso-8859-1', 'yes') + 'ABC/>', Over0('pXY', 'iso-8859-1'));
    end;

    [Test]
    procedure OptionsNeverSet_DeclarationWithoutEncoding()
    // [SCENARIO] XmlWriteOptions never set.
    begin
        Is(48, 'ABC' + D('utf-8') + NL() + '<r />', Over0('dPN', ''));
    end;

    [Test]
    procedure OptionsNeverSet_DeclarationWithoutEncodingLineFeed()
    // [SCENARIO] Never set, line feed in the source.
    begin
        Is(48, 'ABC' + D('utf-8') + NL() + '<r />', Over0('dLN', ''));
    end;

    [Test]
    procedure OptionsNeverSet_LineFeedWindows1252()
    // [SCENARIO] Never set, windows-1252 with a line feed.
    begin
        Is(54, D('windows-1252') + NL() + 'ABCr />', Over0('dL', 'windows-1252'));
    end;

    [Test]
    procedure OptionsNeverSet_LineFeedUtf8()
    // [SCENARIO] Never set, utf-8 with a line feed.
    begin
        Is(50, B() + D('utf-8') + NL() + 'ABCr />', Over0('dL', 'utf-8'));
    end;

    [Test]
    procedure OptionsNeverSet_StandaloneYes()
    // [SCENARIO] Never set, parsed standalone yes.
    begin
        Is(69, DS('windows-1252', 'yes') + NL() + 'ABC/>', Over0('dPY', 'windows-1252'));
    end;

    [Test]
    procedure OptionsNeverSet_BuiltStandaloneYes()
    // [SCENARIO] Never set, built standalone yes.
    begin
        Is(67, DS('iso-8859-1', 'yes') + NL() + 'ABC/>', Over0('dXY', 'iso-8859-1'));
    end;

    [Test]
    procedure OptionsNeverSet_Windows1252()
    // [SCENARIO] Never set, windows-1252.
    begin
        Is(52, D('windows-1252') + NL() + 'ABC/>', Over0('dP', 'windows-1252'));
    end;

    [Test]
    procedure OptionsNeverSet_Utf8()
    // [SCENARIO] Never set, utf-8.
    begin
        Is(48, B() + D('utf-8') + NL() + 'ABC/>', Over0('dP', 'utf-8'));
    end;

    [Test]
    procedure OptionsNeverSet_BuiltUtf8()
    // [SCENARIO] Never set, built utf-8.
    begin
        Is(62, B() + DS('utf-8', '') + NL() + 'ABC/>', Over0('dX', 'utf-8'));
    end;

    [Test]
    procedure OptionsNeverSet_NoDeclaration()
    // [SCENARIO] Never set, no declaration.
    begin
        Is(48, 'ABC' + D('utf-8') + NL() + '<r />', Over0('dN', ''));
    end;

    [Test]
    procedure PreserveTrueThenFalse_Windows1252()
    // [SCENARIO] PreserveWhitespace(true), then (false): indented.
    begin
        Is(52, D('windows-1252') + NL() + 'ABC/>', Over0('tP', 'windows-1252'));
    end;

    [Test]
    procedure PreserveTrueThenFalse_Utf8()
    // [SCENARIO] True then false, utf-8.
    begin
        Is(48, B() + D('utf-8') + NL() + 'ABC/>', Over0('tP', 'utf-8'));
    end;

    [Test]
    procedure PreserveTrueThenFalse_BuiltUtf8()
    // [SCENARIO] True then false, built utf-8.
    begin
        Is(62, B() + DS('utf-8', '') + NL() + 'ABC/>', Over0('tX', 'utf-8'));
    end;

    [Test]
    procedure PreserveTrueThenFalse_NoDeclaration()
    // [SCENARIO] True then false, no declaration.
    begin
        Is(48, 'ABC' + D('utf-8') + NL() + '<r />', Over0('tN', ''));
    end;

    [Test]
    procedure XmlNode_DeclarationWithoutEncoding()
    // [SCENARIO] Through an XmlNode, declaration without encoding.
    begin
        Is(48, 'ABC' + D('utf-8') + NL() + '<r />', Over0('nPN', ''));
    end;

    [Test]
    procedure XmlNode_LineFeedWindows1252()
    // [SCENARIO] Through an XmlNode, line feed in the source.
    begin
        Is(54, D('windows-1252') + NL() + 'ABCr />', Over0('nL', 'windows-1252'));
    end;

    [Test]
    procedure XmlNode_StandaloneYes()
    // [SCENARIO] Through an XmlNode, standalone yes.
    begin
        Is(69, DS('windows-1252', 'yes') + NL() + 'ABC/>', Over0('nPY', 'windows-1252'));
    end;

    [Test]
    procedure Old200_PreserveFalse_NoDeclaration()
    // [SCENARIO] PreserveWhitespace(false) over 200 bytes, no declaration.
    begin
        Is(200, 'ABC' + D('utf-8') + '<r />ghij' + O(150), Cells.Over(200, '', 'oN', '', 'W'));
    end;

    [Test]
    procedure Old200_PreserveFalse_XmlElement()
    // [SCENARIO] An XmlElement with options over 200 bytes.
    begin
        Is(200, 'ABC<r />ij' + O(190), Cells.Over(200, '', 'oE', '', 'W'));
    end;

    [Test]
    procedure Old200_XmlNode_NoDeclaration()
    // [SCENARIO] Through an XmlNode over 200 bytes.
    begin
        Is(200, 'ABC' + D('utf-8') + NL() + '<r />ij' + O(150), Cells.Over(200, '', 'nN', '', 'W'));
    end;

    [Test]
    procedure Old200_XmlNode_XmlElement()
    // [SCENARIO] An XmlElement through an XmlNode over 200 bytes.
    begin
        Is(200, 'ABC<r />ij' + O(190), Cells.Over(200, '', 'nE', '', 'W'));
    end;

    [Test]
    procedure PreserveFalse_XmlElement()
    // [SCENARIO] An XmlElement with options into an empty Blob.
    begin
        Is(8, 'ABC<r />', Over0('oE', ''));
    end;

    [Test]
    procedure XmlNode_XmlElement()
    // [SCENARIO] An XmlElement through an XmlNode into an empty Blob.
    begin
        Is(8, 'ABC<r />', Over0('nE', ''));
    end;

    [Test]
    procedure AfterText_Old5_NoDeclaration()
    // [SCENARIO] Text first, then a document without a declaration.
    begin
        Is(50, '12345ABCml version="1.0" encoding="utf-8"?>\r\n<r />', Cells.Over(5, '12345', 'N', '', 'W'));
    end;

    [Test]
    procedure AfterText_Old5_XmlElement()
    // [SCENARIO] Text first, then an XmlElement.
    begin
        Is(10, '12345ABC/>', Cells.Over(5, '12345', 'E', '', 'W'));
    end;

    [Test]
    procedure AfterText_Old200_XmlElement()
    // [SCENARIO] Text first, then an XmlElement over 200 bytes.
    begin
        Is(200, '12345ABC/>' + O(190), Cells.Over(200, '12345', 'E', '', 'W'));
    end;

    [Test]
    procedure AfterText_PreserveFalse_NoDeclaration()
    // [SCENARIO] Text first, then no declaration with options.
    begin
        Is(48, '12345ABCml version="1.0" encoding="utf-8"?><r />', Cells.Over(5, '12345', 'oN', '', 'W'));
    end;

    [Test]
    procedure StandaloneYes_Windows1252()
    // [SCENARIO] Parsed standalone yes.
    begin
        Is(69, DS('windows-1252', 'yes') + NL() + 'ABC/>', Over0('PY', 'windows-1252'));
    end;

    [Test]
    procedure StandaloneYes_Utf8()
    // [SCENARIO] Parsed standalone yes, utf-8.
    begin
        Is(65, B() + DS('utf-8', 'yes') + NL() + 'ABC/>', Over0('PY', 'utf-8'));
    end;

    [Test]
    procedure StandaloneNo_Windows1252()
    // [SCENARIO] Parsed standalone no.
    begin
        Is(68, DS('windows-1252', 'no') + NL() + 'ABC/>', Over0('PO', 'windows-1252'));
    end;

    [Test]
    procedure StandaloneNo_Utf8()
    // [SCENARIO] Parsed standalone no, utf-8.
    begin
        Is(64, B() + DS('utf-8', 'no') + NL() + 'ABC/>', Over0('PO', 'utf-8'));
    end;

    [Test]
    procedure CommentBeforeRoot_Windows1252()
    // [SCENARIO] A comment before the root.
    begin
        Is(62, D('windows-1252') + NL() + 'ABC-c-->\r\n<r />', Over0('C', 'windows-1252'));
    end;

    [Test]
    procedure CommentBeforeRoot_Utf8()
    // [SCENARIO] A comment before the root, utf-8.
    begin
        Is(58, B() + D('utf-8') + NL() + 'ABC-c-->\r\n<r />', Over0('C', 'utf-8'));
    end;

    [Test]
    procedure CommentAfterRoot_Windows1252()
    // [SCENARIO] A comment after the root.
    begin
        Is(62, D('windows-1252') + NL() + 'ABC/>\r\n<!--c-->', Over0('CA', 'windows-1252'));
    end;

    [Test]
    procedure CommentAfterRoot_Utf8()
    // [SCENARIO] A comment after the root, utf-8.
    begin
        Is(58, B() + D('utf-8') + NL() + 'ABC/>\r\n<!--c-->', Over0('CA', 'utf-8'));
    end;

    [Test]
    procedure ProcessingInstruction_Windows1252()
    // [SCENARIO] A processing instruction before the root.
    begin
        Is(61, D('windows-1252') + NL() + 'ABC q?>\r\n<r />', Over0('I', 'windows-1252'));
    end;

    [Test]
    procedure ProcessingInstruction_Utf8()
    // [SCENARIO] A processing instruction, utf-8.
    begin
        Is(57, B() + D('utf-8') + NL() + 'ABC q?>\r\n<r />', Over0('I', 'utf-8'));
    end;

    [Test]
    procedure DocumentType_Windows1252()
    // [SCENARIO] A document type before the root.
    begin
        Is(52, D('windows-1252') + NL() + 'ABC/>', Over0('T', 'windows-1252'));
    end;

    [Test]
    procedure DocumentType_Utf8()
    // [SCENARIO] A document type, utf-8.
    begin
        Is(48, B() + D('utf-8') + NL() + 'ABC/>', Over0('T', 'utf-8'));
    end;

    [Test]
    procedure RootWithContent_Windows1252()
    // [SCENARIO] A root with an attribute and child elements.
    begin
        Is(83, D('windows-1252') + NL() + Content(), Over0('K', 'windows-1252'));
    end;

    [Test]
    procedure RootWithContent_Utf8()
    // [SCENARIO] A root with content, utf-8.
    begin
        Is(79, B() + D('utf-8') + NL() + Content(), Over0('K', 'utf-8'));
    end;

    [Test]
    procedure CommentWithoutDeclaration()
    // [SCENARIO] A comment and no declaration.
    begin
        Is(58, 'ABC' + D('utf-8') + NL() + '<!--c-->\r\n<r />', Over0('NC', ''));
    end;

    [Test]
    procedure PreserveFalse_RootWithContent()
    // [SCENARIO] A root with content, not indented.
    begin
        Is(71, D('windows-1252') + 'ABCa="1"><b>t</b><c /></r>', Over0('oK', 'windows-1252'));
    end;

    [Test]
    procedure OptionsNeverSet_RootWithContent()
    // [SCENARIO] A root with content, options never set.
    begin
        Is(83, D('windows-1252') + NL() + Content(), Over0('dK', 'windows-1252'));
    end;

    [Test]
    procedure BuiltStandaloneYes_Utf8()
    // [SCENARIO] Built standalone yes, utf-8.
    begin
        Is(65, B() + DS('utf-8', 'yes') + NL() + 'ABC/>', Over0('XY', 'utf-8'));
    end;

    [Test]
    procedure Old200_CommentBeforeRoot()
    // [SCENARIO] A comment before the root over 200 bytes.
    begin
        Is(215, D('windows-1252') + NL() + 'hij' + O(150) + 'ABC-c-->\r\n<r />', Cells.Over(200, '', 'C', 'windows-1252', 'W'));
    end;

    [Test]
    procedure Old200_RootWithContent()
    // [SCENARIO] A root with content over 200 bytes.
    begin
        Is(236, B() + D('utf-8') + NL() + 'defghij' + O(150) + Content(), Cells.Over(200, '', 'K', 'utf-8', 'W'));
    end;

    // Every cell here ends with the same length after the first WriteTo and after the next write.
    local procedure Is(Length: Integer; Bytes: Text; Actual: Text)
    begin
        Assert.AreEqual(StrSubstNo('first=%1 blob=%1:', Length) + Bytes, Actual, 'BC 28.5 wrote these bytes');
    end;

    local procedure Over0(Form: Text; Encoding: Text): Text
    begin
        exit(Cells.Over(0, '', Form, Encoding, 'W'));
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

    local procedure Content(): Text
    begin
        exit('ABCa="1">\r\n  <b>t</b>\r\n  <c />\r\n</r>');
    end;
}
