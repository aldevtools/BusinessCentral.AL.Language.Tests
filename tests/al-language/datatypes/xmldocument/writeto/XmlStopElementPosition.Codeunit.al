// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-writeto-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Xml Invalid Chars Helper (96920); ALTFixtureCleanup
// Probe: measured on a local BC 28.5.54976.60484 service tier; every value asserted below is what that tier produced. The corpus CI matrix checks 27.5 and 29.0 too.
// Area: XmlElement.WriteTo of an element that holds U+0001, by where the element sits. Codeunits 96922 and 96938 measure only the root element of a document. The matrix:
//   - the element is the root of a document, in no document (Detached), a child of the root, or a child of an element in no document; with the character in its namespace also a child of a
//     parent in the same namespace and of a parent in another namespace;
//   - U+0001 in the namespace, in the only text, in the only attribute, or in the namespace of an element that also has an attribute or a text;
//   - eleven ways to call WriteTo: without options and with PreserveWhitespace(true) and (false) into a new OutStream; with the result used; through an XmlNode; into a Text; and with
//     PreserveWhitespace(true) into an OutStream made with TextEncoding::UTF8 and into one that already holds 'abc'.
//   The tests *_NewOutStream hold the calls as a statement into a new OutStream: without options, with PreserveWhitespace(true), and through an XmlNode; *_OtherCalls the other eight.
//   Each cell holds the result or error of WriteTo, then for a stream the bytes of the Blob, and its bytes after WriteText('t') on the same OutStream.
//   Not measured: other characters (codeunit 96923 has them for the root's text), an element with a prefix.
// Facts: where the element sits changes nothing: every position gives the values of the root element. WriteTo raises Argument in every place, on every receiver and with every option, and leaves a Text as it was; with the result used
//   it answers false instead. An OutStream keeps the bytes before the character: \xEF\xBB\xBF<a xmlns=" for the namespace, <a> for the text, <a b=" for the attribute; behind 'abc' there is no byte order mark. The next WriteText
//   starts where the WriteTo started and replaces only as many bytes as it writes, also through an OutStream made with TextEncoding::UTF8 and after 'abc'.
// BC versions: 27.5, 28.5, 29.0

codeunit 96939 "Xml Stop Element Position"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "Xml Invalid Chars Helper";

    [Test]
    procedure XmlElement_WriteTo_Root_Namespace_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(1, 1, 1));
        Observer.Observe('Opt', Cell(1, 1, 2));
        Observer.Observe('PlainNode', Cell(1, 1, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Root_Namespace_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(1, 1, 3));
        Observer.Observe('OptUsed', Cell(1, 1, 4));
        Observer.Observe('OptNode', Cell(1, 1, 5));
        Observer.Observe('OptText', Cell(1, 1, 7));
        Observer.Observe('PlainText', Cell(1, 1, 8));
        Observer.Observe('PlainUsed', Cell(1, 1, 9));
        Observer.Observe('OptUtf8', Cell(1, 1, 10));
        Observer.Observe('OptAfterText', Cell(1, 1, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a xmlns="; then abcta xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Root_Text_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(1, 2, 1));
        Observer.Observe('Opt', Cell(1, 2, 2));
        Observer.Observe('PlainNode', Cell(1, 2, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Root_Text_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(1, 2, 3));
        Observer.Observe('OptUsed', Cell(1, 2, 4));
        Observer.Observe('OptNode', Cell(1, 2, 5));
        Observer.Observe('OptText', Cell(1, 2, 7));
        Observer.Observe('PlainText', Cell(1, 2, 8));
        Observer.Observe('PlainUsed', Cell(1, 2, 9));
        Observer.Observe('OptUtf8', Cell(1, 2, 10));
        Observer.Observe('OptAfterText', Cell(1, 2, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a>; then abcta>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Root_NamespaceWithAttribute_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(1, 3, 1));
        Observer.Observe('Opt', Cell(1, 3, 2));
        Observer.Observe('PlainNode', Cell(1, 3, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Root_NamespaceWithAttribute_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(1, 3, 3));
        Observer.Observe('OptUsed', Cell(1, 3, 4));
        Observer.Observe('OptNode', Cell(1, 3, 5));
        Observer.Observe('OptText', Cell(1, 3, 7));
        Observer.Observe('PlainText', Cell(1, 3, 8));
        Observer.Observe('PlainUsed', Cell(1, 3, 9));
        Observer.Observe('OptUtf8', Cell(1, 3, 10));
        Observer.Observe('OptAfterText', Cell(1, 3, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a b="1" xmlns="; then abcta b="1" xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Root_NamespaceWithText_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(1, 4, 1));
        Observer.Observe('Opt', Cell(1, 4, 2));
        Observer.Observe('PlainNode', Cell(1, 4, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Root_NamespaceWithText_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(1, 4, 3));
        Observer.Observe('OptUsed', Cell(1, 4, 4));
        Observer.Observe('OptNode', Cell(1, 4, 5));
        Observer.Observe('OptText', Cell(1, 4, 7));
        Observer.Observe('PlainText', Cell(1, 4, 8));
        Observer.Observe('PlainUsed', Cell(1, 4, 9));
        Observer.Observe('OptUtf8', Cell(1, 4, 10));
        Observer.Observe('OptAfterText', Cell(1, 4, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a xmlns="; then abcta xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Root_Attribute_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(1, 5, 1));
        Observer.Observe('Opt', Cell(1, 5, 2));
        Observer.Observe('PlainNode', Cell(1, 5, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Root_Attribute_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(1, 5, 3));
        Observer.Observe('OptUsed', Cell(1, 5, 4));
        Observer.Observe('OptNode', Cell(1, 5, 5));
        Observer.Observe('OptText', Cell(1, 5, 7));
        Observer.Observe('PlainText', Cell(1, 5, 8));
        Observer.Observe('PlainUsed', Cell(1, 5, 9));
        Observer.Observe('OptUtf8', Cell(1, 5, 10));
        Observer.Observe('OptAfterText', Cell(1, 5, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a b="; then abcta b="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Detached_Namespace_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(2, 1, 1));
        Observer.Observe('Opt', Cell(2, 1, 2));
        Observer.Observe('PlainNode', Cell(2, 1, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Detached_Namespace_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(2, 1, 3));
        Observer.Observe('OptUsed', Cell(2, 1, 4));
        Observer.Observe('OptNode', Cell(2, 1, 5));
        Observer.Observe('OptText', Cell(2, 1, 7));
        Observer.Observe('PlainText', Cell(2, 1, 8));
        Observer.Observe('PlainUsed', Cell(2, 1, 9));
        Observer.Observe('OptUtf8', Cell(2, 1, 10));
        Observer.Observe('OptAfterText', Cell(2, 1, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a xmlns="; then abcta xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Detached_Text_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(2, 2, 1));
        Observer.Observe('Opt', Cell(2, 2, 2));
        Observer.Observe('PlainNode', Cell(2, 2, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Detached_Text_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(2, 2, 3));
        Observer.Observe('OptUsed', Cell(2, 2, 4));
        Observer.Observe('OptNode', Cell(2, 2, 5));
        Observer.Observe('OptText', Cell(2, 2, 7));
        Observer.Observe('PlainText', Cell(2, 2, 8));
        Observer.Observe('PlainUsed', Cell(2, 2, 9));
        Observer.Observe('OptUtf8', Cell(2, 2, 10));
        Observer.Observe('OptAfterText', Cell(2, 2, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a>; then abcta>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Detached_NamespaceWithAttribute_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(2, 3, 1));
        Observer.Observe('Opt', Cell(2, 3, 2));
        Observer.Observe('PlainNode', Cell(2, 3, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Detached_NamespaceWithAttribute_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(2, 3, 3));
        Observer.Observe('OptUsed', Cell(2, 3, 4));
        Observer.Observe('OptNode', Cell(2, 3, 5));
        Observer.Observe('OptText', Cell(2, 3, 7));
        Observer.Observe('PlainText', Cell(2, 3, 8));
        Observer.Observe('PlainUsed', Cell(2, 3, 9));
        Observer.Observe('OptUtf8', Cell(2, 3, 10));
        Observer.Observe('OptAfterText', Cell(2, 3, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a b="1" xmlns="; then abcta b="1" xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Detached_NamespaceWithText_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(2, 4, 1));
        Observer.Observe('Opt', Cell(2, 4, 2));
        Observer.Observe('PlainNode', Cell(2, 4, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Detached_NamespaceWithText_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(2, 4, 3));
        Observer.Observe('OptUsed', Cell(2, 4, 4));
        Observer.Observe('OptNode', Cell(2, 4, 5));
        Observer.Observe('OptText', Cell(2, 4, 7));
        Observer.Observe('PlainText', Cell(2, 4, 8));
        Observer.Observe('PlainUsed', Cell(2, 4, 9));
        Observer.Observe('OptUtf8', Cell(2, 4, 10));
        Observer.Observe('OptAfterText', Cell(2, 4, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a xmlns="; then abcta xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Detached_Attribute_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(2, 5, 1));
        Observer.Observe('Opt', Cell(2, 5, 2));
        Observer.Observe('PlainNode', Cell(2, 5, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_Detached_Attribute_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(2, 5, 3));
        Observer.Observe('OptUsed', Cell(2, 5, 4));
        Observer.Observe('OptNode', Cell(2, 5, 5));
        Observer.Observe('OptText', Cell(2, 5, 7));
        Observer.Observe('PlainText', Cell(2, 5, 8));
        Observer.Observe('PlainUsed', Cell(2, 5, 9));
        Observer.Observe('OptUtf8', Cell(2, 5, 10));
        Observer.Observe('OptAfterText', Cell(2, 5, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a b="; then abcta b="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfRoot_Namespace_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(3, 1, 1));
        Observer.Observe('Opt', Cell(3, 1, 2));
        Observer.Observe('PlainNode', Cell(3, 1, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfRoot_Namespace_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(3, 1, 3));
        Observer.Observe('OptUsed', Cell(3, 1, 4));
        Observer.Observe('OptNode', Cell(3, 1, 5));
        Observer.Observe('OptText', Cell(3, 1, 7));
        Observer.Observe('PlainText', Cell(3, 1, 8));
        Observer.Observe('PlainUsed', Cell(3, 1, 9));
        Observer.Observe('OptUtf8', Cell(3, 1, 10));
        Observer.Observe('OptAfterText', Cell(3, 1, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a xmlns="; then abcta xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfRoot_Text_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(3, 2, 1));
        Observer.Observe('Opt', Cell(3, 2, 2));
        Observer.Observe('PlainNode', Cell(3, 2, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfRoot_Text_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(3, 2, 3));
        Observer.Observe('OptUsed', Cell(3, 2, 4));
        Observer.Observe('OptNode', Cell(3, 2, 5));
        Observer.Observe('OptText', Cell(3, 2, 7));
        Observer.Observe('PlainText', Cell(3, 2, 8));
        Observer.Observe('PlainUsed', Cell(3, 2, 9));
        Observer.Observe('OptUtf8', Cell(3, 2, 10));
        Observer.Observe('OptAfterText', Cell(3, 2, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a>; then abcta>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfRoot_NamespaceWithAttribute_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(3, 3, 1));
        Observer.Observe('Opt', Cell(3, 3, 2));
        Observer.Observe('PlainNode', Cell(3, 3, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfRoot_NamespaceWithAttribute_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(3, 3, 3));
        Observer.Observe('OptUsed', Cell(3, 3, 4));
        Observer.Observe('OptNode', Cell(3, 3, 5));
        Observer.Observe('OptText', Cell(3, 3, 7));
        Observer.Observe('PlainText', Cell(3, 3, 8));
        Observer.Observe('PlainUsed', Cell(3, 3, 9));
        Observer.Observe('OptUtf8', Cell(3, 3, 10));
        Observer.Observe('OptAfterText', Cell(3, 3, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a b="1" xmlns="; then abcta b="1" xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfRoot_NamespaceWithText_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(3, 4, 1));
        Observer.Observe('Opt', Cell(3, 4, 2));
        Observer.Observe('PlainNode', Cell(3, 4, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfRoot_NamespaceWithText_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(3, 4, 3));
        Observer.Observe('OptUsed', Cell(3, 4, 4));
        Observer.Observe('OptNode', Cell(3, 4, 5));
        Observer.Observe('OptText', Cell(3, 4, 7));
        Observer.Observe('PlainText', Cell(3, 4, 8));
        Observer.Observe('PlainUsed', Cell(3, 4, 9));
        Observer.Observe('OptUtf8', Cell(3, 4, 10));
        Observer.Observe('OptAfterText', Cell(3, 4, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a xmlns="; then abcta xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfRoot_Attribute_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(3, 5, 1));
        Observer.Observe('Opt', Cell(3, 5, 2));
        Observer.Observe('PlainNode', Cell(3, 5, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfRoot_Attribute_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(3, 5, 3));
        Observer.Observe('OptUsed', Cell(3, 5, 4));
        Observer.Observe('OptNode', Cell(3, 5, 5));
        Observer.Observe('OptText', Cell(3, 5, 7));
        Observer.Observe('PlainText', Cell(3, 5, 8));
        Observer.Observe('PlainUsed', Cell(3, 5, 9));
        Observer.Observe('OptUtf8', Cell(3, 5, 10));
        Observer.Observe('OptAfterText', Cell(3, 5, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a b="; then abcta b="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfDetached_Namespace_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(4, 1, 1));
        Observer.Observe('Opt', Cell(4, 1, 2));
        Observer.Observe('PlainNode', Cell(4, 1, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfDetached_Namespace_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(4, 1, 3));
        Observer.Observe('OptUsed', Cell(4, 1, 4));
        Observer.Observe('OptNode', Cell(4, 1, 5));
        Observer.Observe('OptText', Cell(4, 1, 7));
        Observer.Observe('PlainText', Cell(4, 1, 8));
        Observer.Observe('PlainUsed', Cell(4, 1, 9));
        Observer.Observe('OptUtf8', Cell(4, 1, 10));
        Observer.Observe('OptAfterText', Cell(4, 1, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a xmlns="; then abcta xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfDetached_Text_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(4, 2, 1));
        Observer.Observe('Opt', Cell(4, 2, 2));
        Observer.Observe('PlainNode', Cell(4, 2, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfDetached_Text_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(4, 2, 3));
        Observer.Observe('OptUsed', Cell(4, 2, 4));
        Observer.Observe('OptNode', Cell(4, 2, 5));
        Observer.Observe('OptText', Cell(4, 2, 7));
        Observer.Observe('PlainText', Cell(4, 2, 8));
        Observer.Observe('PlainUsed', Cell(4, 2, 9));
        Observer.Observe('OptUtf8', Cell(4, 2, 10));
        Observer.Observe('OptAfterText', Cell(4, 2, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a>; then t\xBB\xBF<a>');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a>; then abcta>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfDetached_NamespaceWithAttribute_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(4, 3, 1));
        Observer.Observe('Opt', Cell(4, 3, 2));
        Observer.Observe('PlainNode', Cell(4, 3, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfDetached_NamespaceWithAttribute_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(4, 3, 3));
        Observer.Observe('OptUsed', Cell(4, 3, 4));
        Observer.Observe('OptNode', Cell(4, 3, 5));
        Observer.Observe('OptText', Cell(4, 3, 7));
        Observer.Observe('PlainText', Cell(4, 3, 8));
        Observer.Observe('PlainUsed', Cell(4, 3, 9));
        Observer.Observe('OptUtf8', Cell(4, 3, 10));
        Observer.Observe('OptAfterText', Cell(4, 3, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a b="1" xmlns="; then t\xBB\xBF<a b="1" xmlns="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a b="1" xmlns="; then abcta b="1" xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfDetached_NamespaceWithText_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(4, 4, 1));
        Observer.Observe('Opt', Cell(4, 4, 2));
        Observer.Observe('PlainNode', Cell(4, 4, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfDetached_NamespaceWithText_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(4, 4, 3));
        Observer.Observe('OptUsed', Cell(4, 4, 4));
        Observer.Observe('OptNode', Cell(4, 4, 5));
        Observer.Observe('OptText', Cell(4, 4, 7));
        Observer.Observe('PlainText', Cell(4, 4, 8));
        Observer.Observe('PlainUsed', Cell(4, 4, 9));
        Observer.Observe('OptUtf8', Cell(4, 4, 10));
        Observer.Observe('OptAfterText', Cell(4, 4, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a xmlns="; then abcta xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfDetached_Attribute_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(4, 5, 1));
        Observer.Observe('Opt', Cell(4, 5, 2));
        Observer.Observe('PlainNode', Cell(4, 5, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfDetached_Attribute_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(4, 5, 3));
        Observer.Observe('OptUsed', Cell(4, 5, 4));
        Observer.Observe('OptNode', Cell(4, 5, 5));
        Observer.Observe('OptText', Cell(4, 5, 7));
        Observer.Observe('PlainText', Cell(4, 5, 8));
        Observer.Observe('PlainUsed', Cell(4, 5, 9));
        Observer.Observe('OptUtf8', Cell(4, 5, 10));
        Observer.Observe('OptAfterText', Cell(4, 5, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a b="; then t\xBB\xBF<a b="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a b="; then abcta b="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfSameNamespace_Namespace_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(5, 1, 1));
        Observer.Observe('Opt', Cell(5, 1, 2));
        Observer.Observe('PlainNode', Cell(5, 1, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfSameNamespace_Namespace_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(5, 1, 3));
        Observer.Observe('OptUsed', Cell(5, 1, 4));
        Observer.Observe('OptNode', Cell(5, 1, 5));
        Observer.Observe('OptText', Cell(5, 1, 7));
        Observer.Observe('PlainText', Cell(5, 1, 8));
        Observer.Observe('PlainUsed', Cell(5, 1, 9));
        Observer.Observe('OptUtf8', Cell(5, 1, 10));
        Observer.Observe('OptAfterText', Cell(5, 1, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a xmlns="; then abcta xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfOtherNamespace_Namespace_u0001_NewOutStream()
    begin
        Initialize();
        Observer.Observe('Plain', Cell(6, 1, 1));
        Observer.Observe('Opt', Cell(6, 1, 2));
        Observer.Observe('PlainNode', Cell(6, 1, 6));
        Observer.Expect('Plain', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('Opt', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('PlainNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_WriteTo_ChildOfOtherNamespace_Namespace_u0001_OtherCalls()
    begin
        Initialize();
        Observer.Observe('OptFalse', Cell(6, 1, 3));
        Observer.Observe('OptUsed', Cell(6, 1, 4));
        Observer.Observe('OptNode', Cell(6, 1, 5));
        Observer.Observe('OptText', Cell(6, 1, 7));
        Observer.Observe('PlainText', Cell(6, 1, 8));
        Observer.Observe('PlainUsed', Cell(6, 1, 9));
        Observer.Observe('OptUtf8', Cell(6, 1, 10));
        Observer.Observe('OptAfterText', Cell(6, 1, 11));
        Observer.Expect('OptFalse', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptNode', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptText', 'Argument; text before');
        Observer.Expect('PlainText', 'Argument; text before');
        Observer.Expect('PlainUsed', 'ok used false; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptUtf8', 'Argument; blob \xEF\xBB\xBF<a xmlns="; then t\xBB\xBF<a xmlns="');
        Observer.Expect('OptAfterText', 'Argument; blob abc<a xmlns="; then abcta xmlns="');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Cleanup: Codeunit "ALTFixtureCleanup";
    begin
        Cleanup.Initialize();
    end;

    local procedure Cell(Position: Integer; Place: Integer; Way: Integer): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Element: XmlElement;
        Doc: XmlDocument;
        Parent: XmlElement;
        OutS: OutStream;
        Written: Text;
        Used: Boolean;
        Result: Text;
    begin
        BuildElement(Position, Place, Doc, Parent, Element);
        if Way = 10 then
            TempBlob.CreateOutStream(OutS, TextEncoding::UTF8)
        else
            TempBlob.CreateOutStream(OutS);
        if Way = 11 then
            OutS.WriteText('abc');
        Written := 'before';
        ClearLastError();
        if TryWrite(Way, Element, OutS, Written, Used) then
            Result := 'ok'
        else
            Result := GetLastErrorCode();
        if Way in [4, 9] then
            Result += ' used ' + Format(Used, 0, 9);
        if Way in [7, 8] then
            exit(Result + '; text ' + Helper.Esc(Written));
        Result += '; blob ' + BlobBytes(TempBlob);
        OutS.WriteText('t');
        exit(Result + '; then ' + BlobBytes(TempBlob));
    end;

    // The element sits as Position says: 1 root of a document, 2 in no document, 3 child of the root of a document, 4 child of an element in no
    // document, 5 child of a root in the same namespace, 6 child of a root in another namespace.
    local procedure BuildElement(Position: Integer; Place: Integer; var Doc: XmlDocument; var Parent: XmlElement; var Element: XmlElement)
    var
        Bad: Text;
        Node: XmlNode;
    begin
        Bad := 'x' + Helper.Ch(1) + 'y';
        case Place of
            1:
                Element := XmlElement.Create('a', Bad);
            2:
                Element := XmlElement.Create('a', '', Bad);
            3:
                begin
                    Element := XmlElement.Create('a', Bad);
                    Element.SetAttribute('b', '1');
                end;
            4:
                Element := XmlElement.Create('a', Bad, 'u');
            5:
                begin
                    Element := XmlElement.Create('a');
                    Element.SetAttribute('b', Bad);
                end;
        end;
        Doc := XmlDocument.Create();
        case Position of
            1:
                begin
                    Doc.Add(Element);
                    Doc.GetRoot(Element);
                end;
            3, 4:
                Parent := XmlElement.Create('p');
            5:
                Parent := XmlElement.Create('p', Bad);
            6:
                Parent := XmlElement.Create('p', 'urn:p');
        end;
        if Position < 3 then
            exit;
        Parent.Add(Element);
        if Position <> 4 then begin
            Doc.Add(Parent);
            Doc.GetRoot(Parent);
        end;
        Parent.GetChildNodes().Get(1, Node);
        Element := Node.AsXmlElement();
    end;

    [TryFunction]
    local procedure TryWrite(Way: Integer; var Element: XmlElement; var OutS: OutStream; var Written: Text; var Used: Boolean)
    var
        Opt: XmlWriteOptions;
    begin
        Opt.PreserveWhitespace(Way <> 3);
        case Way of
            1:
                Element.WriteTo(OutS);
            2, 3, 10, 11:
                Element.WriteTo(Opt, OutS);
            4:
                Used := Element.WriteTo(Opt, OutS);
            5:
                Element.AsXmlNode().WriteTo(Opt, OutS);
            6:
                Element.AsXmlNode().WriteTo(OutS);
            7:
                Element.WriteTo(Opt, Written);
            8:
                Element.WriteTo(Written);
            9:
                Used := Element.WriteTo(OutS);
        end;
    end;

    // The bytes of the Blob: printable ASCII as is, every other byte as \xHH.
    local procedure BlobBytes(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InS: InStream;
        B: Byte;
        Code: Integer;
        Hex: Text;
        C: Text[1];
        Result: Text;
    begin
        Hex := '0123456789ABCDEF';
        TempBlob.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.Read(B);
            Code := B;
            if (Code < 32) or (Code > 126) then
                Result += '\x' + CopyStr(Hex, (Code div 16) + 1, 1) + CopyStr(Hex, (Code mod 16) + 1, 1)
            else begin
                C[1] := Code;
                Result += C;
            end;
        end;
        exit(Result);
    end;
}
