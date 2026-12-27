// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Xml Invalid Chars Helper (96920); ALTFixtureCleanup
// Probe: measured on local BC 27.5, 28.5 and 29.0 service tiers (al-runner issue 10199); every literal asserted below is what those tiers produced. The corpus CI matrix checks the same versions.
// Facts: U+0001 and TAB at each location, written on every path: XmlDocument.WriteTo(Text / OutStream), with XmlWriteOptions PreserveWhitespace (Text / OutStream), XmlElement.WriteTo(Text / OutStream), XmlNode.WriteTo(Text / OutStream) of the node that holds the character, the WriteTo of its own type (XmlAttribute, XmlText, XmlComment, XmlCData, XmlProcessingInstruction), WriteTo of each node of XmlDocument.GetChildNodes, and XmlElement.InnerXml. Every WriteTo raises Argument for U+0001; an OutStream keeps the bytes written before the bad character. InnerXml does not raise: it writes U+0001 in text as &#x1; and keeps it raw in a comment, CDATA or processing instruction.
// Area of the OutStream_AfterWriteTo_* tests, measured on a local BC 28.5.54976.60484 service tier: the bytes of a Blob after a WriteTo into one OutStream and one or two more steps
//   on that OutStream (21 steps). The first WriteTo stops at U+0001 in one of six ways (document or element with the character in a text or in the namespace of the root, a text node; with
//   and without XmlWriteOptions) or writes a valid document (two controls). A caught stop leaves the same state as a WriteTo that ends: the bytes stay in the Blob, and the next write starts at
//   the first byte again and replaces only as many bytes as it writes. So WriteText('t') gives t\xBB\xBF<?xml ... and a second document keeps the end of a longer first one. WriteText moves the
//   position: a second WriteText continues behind it, and a document written there has no byte order mark. CopyStream without a length leaves only what it copies (nothing from an empty Blob),
//   except from the same Blob after ReadText(T, 5): then the Blob holds its bytes twice. CopyStream with length 0, WriteText(''), a caught WriteTo of an unassigned XmlNode, a new OutStream and
//   Clear(OutStream) change no byte.
// BC versions: 27.5, 28.5, 29.0

codeunit 96922 "Xml Invalid Chars Paths"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "Xml Invalid Chars Helper";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure ElemText_u0001_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(1, 1, 1));
        Observer.Observe('DocStream', Helper.Cell(1, 1, 2));
        Observer.Observe('ElemText', Helper.Cell(1, 1, 3));
        Observer.Observe('ElemStream', Helper.Cell(1, 1, 4));
        Observer.Observe('NodeText', Helper.Cell(1, 1, 5));
        Observer.Observe('NodeStream', Helper.Cell(1, 1, 6));
        Observer.Observe('DocOptText', Helper.Cell(1, 1, 7));
        Observer.Observe('DocOptStream', Helper.Cell(1, 1, 8));
        Observer.Observe('ChildNodes', Helper.Cell(1, 1, 9));
        Observer.Observe('InnerXml', Helper.Cell(1, 1, 10));
        Observer.Observe('TypedText', Helper.Cell(1, 1, 11));
        Observer.Expect('DocText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('ElemText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('ElemStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('NodeText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('NodeStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('DocOptText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocOptStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('ChildNodes', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('InnerXml', 'ok x&#x1;y');
        Observer.Expect('TypedText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_u0009_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(1, 9, 1));
        Observer.Observe('DocStream', Helper.Cell(1, 9, 2));
        Observer.Observe('ElemText', Helper.Cell(1, 9, 3));
        Observer.Observe('ElemStream', Helper.Cell(1, 9, 4));
        Observer.Observe('NodeText', Helper.Cell(1, 9, 5));
        Observer.Observe('NodeStream', Helper.Cell(1, 9, 6));
        Observer.Observe('DocOptText', Helper.Cell(1, 9, 7));
        Observer.Observe('DocOptStream', Helper.Cell(1, 9, 8));
        Observer.Observe('ChildNodes', Helper.Cell(1, 9, 9));
        Observer.Observe('InnerXml', Helper.Cell(1, 9, 10));
        Observer.Observe('TypedText', Helper.Cell(1, 9, 11));
        Observer.Expect('DocText', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u0009y</a>');
        Observer.Expect('DocStream', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>x\x09y</a>');
        Observer.Expect('ElemText', 'ok <a>x\u0009y</a>');
        Observer.Expect('ElemStream', 'ok \xEF\xBB\xBF<a>x\x09y</a>');
        Observer.Expect('NodeText', 'ok <a>x\u0009y</a>');
        Observer.Expect('NodeStream', 'ok \xEF\xBB\xBF<a>x\x09y</a>');
        Observer.Expect('DocOptText', 'ok <?xml version="1.0" encoding="utf-16"?><a>x\u0009y</a>');
        Observer.Expect('DocOptStream', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>x\x09y</a>');
        Observer.Expect('ChildNodes', 'ok <a>x\u0009y</a>|');
        Observer.Expect('InnerXml', 'ok x\u0009y');
        Observer.Expect('TypedText', 'ok <a>x\u0009y</a>');
        Observer.Verify();
    end;

    [Test]
    procedure TextNode_u0001_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(2, 1, 1));
        Observer.Observe('DocStream', Helper.Cell(2, 1, 2));
        Observer.Observe('ElemText', Helper.Cell(2, 1, 3));
        Observer.Observe('ElemStream', Helper.Cell(2, 1, 4));
        Observer.Observe('NodeText', Helper.Cell(2, 1, 5));
        Observer.Observe('NodeStream', Helper.Cell(2, 1, 6));
        Observer.Observe('DocOptText', Helper.Cell(2, 1, 7));
        Observer.Observe('DocOptStream', Helper.Cell(2, 1, 8));
        Observer.Observe('ChildNodes', Helper.Cell(2, 1, 9));
        Observer.Observe('InnerXml', Helper.Cell(2, 1, 10));
        Observer.Observe('TypedText', Helper.Cell(2, 1, 11));
        Observer.Expect('DocText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('ElemText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('ElemStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('NodeText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('NodeStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF');
        Observer.Expect('DocOptText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocOptStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('ChildNodes', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('InnerXml', 'ok x&#x1;y');
        Observer.Expect('TypedText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Verify();
    end;

    [Test]
    procedure TextNode_u0009_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(2, 9, 1));
        Observer.Observe('DocStream', Helper.Cell(2, 9, 2));
        Observer.Observe('ElemText', Helper.Cell(2, 9, 3));
        Observer.Observe('ElemStream', Helper.Cell(2, 9, 4));
        Observer.Observe('NodeText', Helper.Cell(2, 9, 5));
        Observer.Observe('NodeStream', Helper.Cell(2, 9, 6));
        Observer.Observe('DocOptText', Helper.Cell(2, 9, 7));
        Observer.Observe('DocOptStream', Helper.Cell(2, 9, 8));
        Observer.Observe('ChildNodes', Helper.Cell(2, 9, 9));
        Observer.Observe('InnerXml', Helper.Cell(2, 9, 10));
        Observer.Observe('TypedText', Helper.Cell(2, 9, 11));
        Observer.Expect('DocText', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u0009y</a>');
        Observer.Expect('DocStream', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>x\x09y</a>');
        Observer.Expect('ElemText', 'ok <a>x\u0009y</a>');
        Observer.Expect('ElemStream', 'ok \xEF\xBB\xBF<a>x\x09y</a>');
        Observer.Expect('NodeText', 'ok x\u0009y');
        Observer.Expect('NodeStream', 'ok \xEF\xBB\xBFx\x09y');
        Observer.Expect('DocOptText', 'ok <?xml version="1.0" encoding="utf-16"?><a>x\u0009y</a>');
        Observer.Expect('DocOptStream', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>x\x09y</a>');
        Observer.Expect('ChildNodes', 'ok <a>x\u0009y</a>|');
        Observer.Expect('InnerXml', 'ok x\u0009y');
        Observer.Expect('TypedText', 'ok x\u0009y');
        Observer.Verify();
    end;

    [Test]
    procedure SetAttrValue_u0001_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(3, 1, 1));
        Observer.Observe('DocStream', Helper.Cell(3, 1, 2));
        Observer.Observe('ElemText', Helper.Cell(3, 1, 3));
        Observer.Observe('ElemStream', Helper.Cell(3, 1, 4));
        Observer.Observe('NodeText', Helper.Cell(3, 1, 5));
        Observer.Observe('NodeStream', Helper.Cell(3, 1, 6));
        Observer.Observe('DocOptText', Helper.Cell(3, 1, 7));
        Observer.Observe('DocOptStream', Helper.Cell(3, 1, 8));
        Observer.Observe('ChildNodes', Helper.Cell(3, 1, 9));
        Observer.Observe('InnerXml', Helper.Cell(3, 1, 10));
        Observer.Observe('TypedText', Helper.Cell(3, 1, 11));
        Observer.Expect('DocText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a b="');
        Observer.Expect('ElemText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('ElemStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a b="');
        Observer.Expect('NodeText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('NodeStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocOptText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocOptStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a b="');
        Observer.Expect('ChildNodes', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('InnerXml', 'ok ');
        Observer.Expect('TypedText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Verify();
    end;

    [Test]
    procedure SetAttrValue_u0009_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(3, 9, 1));
        Observer.Observe('DocStream', Helper.Cell(3, 9, 2));
        Observer.Observe('ElemText', Helper.Cell(3, 9, 3));
        Observer.Observe('ElemStream', Helper.Cell(3, 9, 4));
        Observer.Observe('NodeText', Helper.Cell(3, 9, 5));
        Observer.Observe('NodeStream', Helper.Cell(3, 9, 6));
        Observer.Observe('DocOptText', Helper.Cell(3, 9, 7));
        Observer.Observe('DocOptStream', Helper.Cell(3, 9, 8));
        Observer.Observe('ChildNodes', Helper.Cell(3, 9, 9));
        Observer.Observe('InnerXml', Helper.Cell(3, 9, 10));
        Observer.Observe('TypedText', Helper.Cell(3, 9, 11));
        Observer.Expect('DocText', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x&#x9;y" />');
        Observer.Expect('DocStream', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a b="x&#x9;y" />');
        Observer.Expect('ElemText', 'ok <a b="x&#x9;y" />');
        Observer.Expect('ElemStream', 'ok \xEF\xBB\xBF<a b="x&#x9;y" />');
        Observer.Expect('NodeText', 'ok b="x&#x9;y"');
        Observer.Expect('NodeStream', 'ok b="x&#x9;y"');
        Observer.Expect('DocOptText', 'ok <?xml version="1.0" encoding="utf-16"?><a b="x&#x9;y" />');
        Observer.Expect('DocOptStream', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a b="x&#x9;y" />');
        Observer.Expect('ChildNodes', 'ok <a b="x&#x9;y" />|');
        Observer.Expect('InnerXml', 'ok ');
        Observer.Expect('TypedText', 'ok b="x&#x9;y"');
        Observer.Verify();
    end;

    [Test]
    procedure AttrValue_u0001_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(4, 1, 1));
        Observer.Observe('DocStream', Helper.Cell(4, 1, 2));
        Observer.Observe('ElemText', Helper.Cell(4, 1, 3));
        Observer.Observe('ElemStream', Helper.Cell(4, 1, 4));
        Observer.Observe('NodeText', Helper.Cell(4, 1, 5));
        Observer.Observe('NodeStream', Helper.Cell(4, 1, 6));
        Observer.Observe('DocOptText', Helper.Cell(4, 1, 7));
        Observer.Observe('DocOptStream', Helper.Cell(4, 1, 8));
        Observer.Observe('ChildNodes', Helper.Cell(4, 1, 9));
        Observer.Observe('InnerXml', Helper.Cell(4, 1, 10));
        Observer.Observe('TypedText', Helper.Cell(4, 1, 11));
        Observer.Expect('DocText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a b="');
        Observer.Expect('ElemText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('ElemStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a b="');
        Observer.Expect('NodeText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('NodeStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocOptText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocOptStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a b="');
        Observer.Expect('ChildNodes', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('InnerXml', 'ok ');
        Observer.Expect('TypedText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Verify();
    end;

    [Test]
    procedure AttrValue_u0009_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(4, 9, 1));
        Observer.Observe('DocStream', Helper.Cell(4, 9, 2));
        Observer.Observe('ElemText', Helper.Cell(4, 9, 3));
        Observer.Observe('ElemStream', Helper.Cell(4, 9, 4));
        Observer.Observe('NodeText', Helper.Cell(4, 9, 5));
        Observer.Observe('NodeStream', Helper.Cell(4, 9, 6));
        Observer.Observe('DocOptText', Helper.Cell(4, 9, 7));
        Observer.Observe('DocOptStream', Helper.Cell(4, 9, 8));
        Observer.Observe('ChildNodes', Helper.Cell(4, 9, 9));
        Observer.Observe('InnerXml', Helper.Cell(4, 9, 10));
        Observer.Observe('TypedText', Helper.Cell(4, 9, 11));
        Observer.Expect('DocText', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x&#x9;y" />');
        Observer.Expect('DocStream', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a b="x&#x9;y" />');
        Observer.Expect('ElemText', 'ok <a b="x&#x9;y" />');
        Observer.Expect('ElemStream', 'ok \xEF\xBB\xBF<a b="x&#x9;y" />');
        Observer.Expect('NodeText', 'ok b="x&#x9;y"');
        Observer.Expect('NodeStream', 'ok b="x&#x9;y"');
        Observer.Expect('DocOptText', 'ok <?xml version="1.0" encoding="utf-16"?><a b="x&#x9;y" />');
        Observer.Expect('DocOptStream', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a b="x&#x9;y" />');
        Observer.Expect('ChildNodes', 'ok <a b="x&#x9;y" />|');
        Observer.Expect('InnerXml', 'ok ');
        Observer.Expect('TypedText', 'ok b="x&#x9;y"');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_u0001_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(5, 1, 1));
        Observer.Observe('DocStream', Helper.Cell(5, 1, 2));
        Observer.Observe('ElemText', Helper.Cell(5, 1, 3));
        Observer.Observe('ElemStream', Helper.Cell(5, 1, 4));
        Observer.Observe('NodeText', Helper.Cell(5, 1, 5));
        Observer.Observe('NodeStream', Helper.Cell(5, 1, 6));
        Observer.Observe('DocOptText', Helper.Cell(5, 1, 7));
        Observer.Observe('DocOptStream', Helper.Cell(5, 1, 8));
        Observer.Observe('ChildNodes', Helper.Cell(5, 1, 9));
        Observer.Observe('InnerXml', Helper.Cell(5, 1, 10));
        Observer.Observe('TypedText', Helper.Cell(5, 1, 11));
        Observer.Expect('DocText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>\x0D\x0A  <!--');
        Observer.Expect('ElemText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('ElemStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>\x0D\x0A  <!--');
        Observer.Expect('NodeText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('NodeStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<!--');
        Observer.Expect('DocOptText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocOptStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a><!--');
        Observer.Expect('ChildNodes', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('InnerXml', 'ok <!--x\u0001y-->');
        Observer.Expect('TypedText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_u0009_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(5, 9, 1));
        Observer.Observe('DocStream', Helper.Cell(5, 9, 2));
        Observer.Observe('ElemText', Helper.Cell(5, 9, 3));
        Observer.Observe('ElemStream', Helper.Cell(5, 9, 4));
        Observer.Observe('NodeText', Helper.Cell(5, 9, 5));
        Observer.Observe('NodeStream', Helper.Cell(5, 9, 6));
        Observer.Observe('DocOptText', Helper.Cell(5, 9, 7));
        Observer.Observe('DocOptStream', Helper.Cell(5, 9, 8));
        Observer.Observe('ChildNodes', Helper.Cell(5, 9, 9));
        Observer.Observe('InnerXml', Helper.Cell(5, 9, 10));
        Observer.Observe('TypedText', Helper.Cell(5, 9, 11));
        Observer.Expect('DocText', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <!--x\u0009y-->\u000D\u000A</a>');
        Observer.Expect('DocStream', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>\x0D\x0A  <!--x\x09y-->\x0D\x0A</a>');
        Observer.Expect('ElemText', 'ok <a>\u000D\u000A  <!--x\u0009y-->\u000D\u000A</a>');
        Observer.Expect('ElemStream', 'ok \xEF\xBB\xBF<a>\x0D\x0A  <!--x\x09y-->\x0D\x0A</a>');
        Observer.Expect('NodeText', 'ok <!--x\u0009y-->');
        Observer.Expect('NodeStream', 'ok \xEF\xBB\xBF<!--x\x09y-->');
        Observer.Expect('DocOptText', 'ok <?xml version="1.0" encoding="utf-16"?><a><!--x\u0009y--></a>');
        Observer.Expect('DocOptStream', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a><!--x\x09y--></a>');
        Observer.Expect('ChildNodes', 'ok <a>\u000D\u000A  <!--x\u0009y-->\u000D\u000A</a>|');
        Observer.Expect('InnerXml', 'ok <!--x\u0009y-->');
        Observer.Expect('TypedText', 'ok <!--x\u0009y-->');
        Observer.Verify();
    end;

    [Test]
    procedure CData_u0001_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(6, 1, 1));
        Observer.Observe('DocStream', Helper.Cell(6, 1, 2));
        Observer.Observe('ElemText', Helper.Cell(6, 1, 3));
        Observer.Observe('ElemStream', Helper.Cell(6, 1, 4));
        Observer.Observe('NodeText', Helper.Cell(6, 1, 5));
        Observer.Observe('NodeStream', Helper.Cell(6, 1, 6));
        Observer.Observe('DocOptText', Helper.Cell(6, 1, 7));
        Observer.Observe('DocOptStream', Helper.Cell(6, 1, 8));
        Observer.Observe('ChildNodes', Helper.Cell(6, 1, 9));
        Observer.Observe('InnerXml', Helper.Cell(6, 1, 10));
        Observer.Observe('TypedText', Helper.Cell(6, 1, 11));
        Observer.Expect('DocText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a><![CDATA[');
        Observer.Expect('ElemText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('ElemStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a><![CDATA[');
        Observer.Expect('NodeText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('NodeStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<![CDATA[');
        Observer.Expect('DocOptText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocOptStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a><![CDATA[');
        Observer.Expect('ChildNodes', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('InnerXml', 'ok <![CDATA[x\u0001y]]>');
        Observer.Expect('TypedText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Verify();
    end;

    [Test]
    procedure CData_u0009_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(6, 9, 1));
        Observer.Observe('DocStream', Helper.Cell(6, 9, 2));
        Observer.Observe('ElemText', Helper.Cell(6, 9, 3));
        Observer.Observe('ElemStream', Helper.Cell(6, 9, 4));
        Observer.Observe('NodeText', Helper.Cell(6, 9, 5));
        Observer.Observe('NodeStream', Helper.Cell(6, 9, 6));
        Observer.Observe('DocOptText', Helper.Cell(6, 9, 7));
        Observer.Observe('DocOptStream', Helper.Cell(6, 9, 8));
        Observer.Observe('ChildNodes', Helper.Cell(6, 9, 9));
        Observer.Observe('InnerXml', Helper.Cell(6, 9, 10));
        Observer.Observe('TypedText', Helper.Cell(6, 9, 11));
        Observer.Expect('DocText', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a><![CDATA[x\u0009y]]></a>');
        Observer.Expect('DocStream', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a><![CDATA[x\x09y]]></a>');
        Observer.Expect('ElemText', 'ok <a><![CDATA[x\u0009y]]></a>');
        Observer.Expect('ElemStream', 'ok \xEF\xBB\xBF<a><![CDATA[x\x09y]]></a>');
        Observer.Expect('NodeText', 'ok <![CDATA[x\u0009y]]>');
        Observer.Expect('NodeStream', 'ok \xEF\xBB\xBF<![CDATA[x\x09y]]>');
        Observer.Expect('DocOptText', 'ok <?xml version="1.0" encoding="utf-16"?><a><![CDATA[x\u0009y]]></a>');
        Observer.Expect('DocOptStream', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a><![CDATA[x\x09y]]></a>');
        Observer.Expect('ChildNodes', 'ok <a><![CDATA[x\u0009y]]></a>|');
        Observer.Expect('InnerXml', 'ok <![CDATA[x\u0009y]]>');
        Observer.Expect('TypedText', 'ok <![CDATA[x\u0009y]]>');
        Observer.Verify();
    end;

    [Test]
    procedure PIData_u0001_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(7, 1, 1));
        Observer.Observe('DocStream', Helper.Cell(7, 1, 2));
        Observer.Observe('ElemText', Helper.Cell(7, 1, 3));
        Observer.Observe('ElemStream', Helper.Cell(7, 1, 4));
        Observer.Observe('NodeText', Helper.Cell(7, 1, 5));
        Observer.Observe('NodeStream', Helper.Cell(7, 1, 6));
        Observer.Observe('DocOptText', Helper.Cell(7, 1, 7));
        Observer.Observe('DocOptStream', Helper.Cell(7, 1, 8));
        Observer.Observe('ChildNodes', Helper.Cell(7, 1, 9));
        Observer.Observe('InnerXml', Helper.Cell(7, 1, 10));
        Observer.Observe('TypedText', Helper.Cell(7, 1, 11));
        Observer.Expect('DocText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>\x0D\x0A  <?t ');
        Observer.Expect('ElemText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('ElemStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>\x0D\x0A  <?t ');
        Observer.Expect('NodeText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('NodeStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?t ');
        Observer.Expect('DocOptText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocOptStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a><?t ');
        Observer.Expect('ChildNodes', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('InnerXml', 'ok <?t x\u0001y?>');
        Observer.Expect('TypedText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Verify();
    end;

    [Test]
    procedure PIData_u0009_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(7, 9, 1));
        Observer.Observe('DocStream', Helper.Cell(7, 9, 2));
        Observer.Observe('ElemText', Helper.Cell(7, 9, 3));
        Observer.Observe('ElemStream', Helper.Cell(7, 9, 4));
        Observer.Observe('NodeText', Helper.Cell(7, 9, 5));
        Observer.Observe('NodeStream', Helper.Cell(7, 9, 6));
        Observer.Observe('DocOptText', Helper.Cell(7, 9, 7));
        Observer.Observe('DocOptStream', Helper.Cell(7, 9, 8));
        Observer.Observe('ChildNodes', Helper.Cell(7, 9, 9));
        Observer.Observe('InnerXml', Helper.Cell(7, 9, 10));
        Observer.Observe('TypedText', Helper.Cell(7, 9, 11));
        Observer.Expect('DocText', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <?t x\u0009y?>\u000D\u000A</a>');
        Observer.Expect('DocStream', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>\x0D\x0A  <?t x\x09y?>\x0D\x0A</a>');
        Observer.Expect('ElemText', 'ok <a>\u000D\u000A  <?t x\u0009y?>\u000D\u000A</a>');
        Observer.Expect('ElemStream', 'ok \xEF\xBB\xBF<a>\x0D\x0A  <?t x\x09y?>\x0D\x0A</a>');
        Observer.Expect('NodeText', 'ok <?t x\u0009y?>');
        Observer.Expect('NodeStream', 'ok \xEF\xBB\xBF<?t x\x09y?>');
        Observer.Expect('DocOptText', 'ok <?xml version="1.0" encoding="utf-16"?><a><?t x\u0009y?></a>');
        Observer.Expect('DocOptStream', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a><?t x\x09y?></a>');
        Observer.Expect('ChildNodes', 'ok <a>\u000D\u000A  <?t x\u0009y?>\u000D\u000A</a>|');
        Observer.Expect('InnerXml', 'ok <?t x\u0009y?>');
        Observer.Expect('TypedText', 'ok <?t x\u0009y?>');
        Observer.Verify();
    end;

    [Test]
    procedure ElemName_u0001_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(8, 1, 1));
        Observer.Observe('DocStream', Helper.Cell(8, 1, 2));
        Observer.Observe('ElemText', Helper.Cell(8, 1, 3));
        Observer.Observe('ElemStream', Helper.Cell(8, 1, 4));
        Observer.Observe('NodeText', Helper.Cell(8, 1, 5));
        Observer.Observe('NodeStream', Helper.Cell(8, 1, 6));
        Observer.Observe('DocOptText', Helper.Cell(8, 1, 7));
        Observer.Observe('DocOptStream', Helper.Cell(8, 1, 8));
        Observer.Observe('ChildNodes', Helper.Cell(8, 1, 9));
        Observer.Observe('InnerXml', Helper.Cell(8, 1, 10));
        Observer.Observe('TypedText', Helper.Cell(8, 1, 11));
        Observer.Expect('DocText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ElemText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ElemStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('NodeText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('NodeStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocOptText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocOptStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ChildNodes', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('InnerXml', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('TypedText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Verify();
    end;

    [Test]
    procedure ElemName_u0009_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(8, 9, 1));
        Observer.Observe('DocStream', Helper.Cell(8, 9, 2));
        Observer.Observe('ElemText', Helper.Cell(8, 9, 3));
        Observer.Observe('ElemStream', Helper.Cell(8, 9, 4));
        Observer.Observe('NodeText', Helper.Cell(8, 9, 5));
        Observer.Observe('NodeStream', Helper.Cell(8, 9, 6));
        Observer.Observe('DocOptText', Helper.Cell(8, 9, 7));
        Observer.Observe('DocOptStream', Helper.Cell(8, 9, 8));
        Observer.Observe('ChildNodes', Helper.Cell(8, 9, 9));
        Observer.Observe('InnerXml', Helper.Cell(8, 9, 10));
        Observer.Observe('TypedText', Helper.Cell(8, 9, 11));
        Observer.Expect('DocText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ElemText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ElemStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('NodeText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('NodeStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocOptText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocOptStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ChildNodes', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('InnerXml', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('TypedText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Verify();
    end;

    [Test]
    procedure SetAttrName_u0001_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(9, 1, 1));
        Observer.Observe('DocStream', Helper.Cell(9, 1, 2));
        Observer.Observe('ElemText', Helper.Cell(9, 1, 3));
        Observer.Observe('ElemStream', Helper.Cell(9, 1, 4));
        Observer.Observe('NodeText', Helper.Cell(9, 1, 5));
        Observer.Observe('NodeStream', Helper.Cell(9, 1, 6));
        Observer.Observe('DocOptText', Helper.Cell(9, 1, 7));
        Observer.Observe('DocOptStream', Helper.Cell(9, 1, 8));
        Observer.Observe('ChildNodes', Helper.Cell(9, 1, 9));
        Observer.Observe('InnerXml', Helper.Cell(9, 1, 10));
        Observer.Observe('TypedText', Helper.Cell(9, 1, 11));
        Observer.Expect('DocText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ElemText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ElemStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('NodeText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('NodeStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocOptText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocOptStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ChildNodes', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('InnerXml', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('TypedText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Verify();
    end;

    [Test]
    procedure SetAttrName_u0009_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(9, 9, 1));
        Observer.Observe('DocStream', Helper.Cell(9, 9, 2));
        Observer.Observe('ElemText', Helper.Cell(9, 9, 3));
        Observer.Observe('ElemStream', Helper.Cell(9, 9, 4));
        Observer.Observe('NodeText', Helper.Cell(9, 9, 5));
        Observer.Observe('NodeStream', Helper.Cell(9, 9, 6));
        Observer.Observe('DocOptText', Helper.Cell(9, 9, 7));
        Observer.Observe('DocOptStream', Helper.Cell(9, 9, 8));
        Observer.Observe('ChildNodes', Helper.Cell(9, 9, 9));
        Observer.Observe('InnerXml', Helper.Cell(9, 9, 10));
        Observer.Observe('TypedText', Helper.Cell(9, 9, 11));
        Observer.Expect('DocText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ElemText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ElemStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('NodeText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('NodeStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocOptText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocOptStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ChildNodes', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('InnerXml', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('TypedText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Verify();
    end;

    [Test]
    procedure AttrName_u0001_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(10, 1, 1));
        Observer.Observe('DocStream', Helper.Cell(10, 1, 2));
        Observer.Observe('ElemText', Helper.Cell(10, 1, 3));
        Observer.Observe('ElemStream', Helper.Cell(10, 1, 4));
        Observer.Observe('NodeText', Helper.Cell(10, 1, 5));
        Observer.Observe('NodeStream', Helper.Cell(10, 1, 6));
        Observer.Observe('DocOptText', Helper.Cell(10, 1, 7));
        Observer.Observe('DocOptStream', Helper.Cell(10, 1, 8));
        Observer.Observe('ChildNodes', Helper.Cell(10, 1, 9));
        Observer.Observe('InnerXml', Helper.Cell(10, 1, 10));
        Observer.Observe('TypedText', Helper.Cell(10, 1, 11));
        Observer.Expect('DocText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ElemText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ElemStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('NodeText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('NodeStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocOptText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocOptStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ChildNodes', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('InnerXml', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('TypedText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Verify();
    end;

    [Test]
    procedure AttrName_u0009_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(10, 9, 1));
        Observer.Observe('DocStream', Helper.Cell(10, 9, 2));
        Observer.Observe('ElemText', Helper.Cell(10, 9, 3));
        Observer.Observe('ElemStream', Helper.Cell(10, 9, 4));
        Observer.Observe('NodeText', Helper.Cell(10, 9, 5));
        Observer.Observe('NodeStream', Helper.Cell(10, 9, 6));
        Observer.Observe('DocOptText', Helper.Cell(10, 9, 7));
        Observer.Observe('DocOptStream', Helper.Cell(10, 9, 8));
        Observer.Observe('ChildNodes', Helper.Cell(10, 9, 9));
        Observer.Observe('InnerXml', Helper.Cell(10, 9, 10));
        Observer.Observe('TypedText', Helper.Cell(10, 9, 11));
        Observer.Expect('DocText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ElemText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ElemStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('NodeText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('NodeStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocOptText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocOptStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ChildNodes', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('InnerXml', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('TypedText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Verify();
    end;

    [Test]
    procedure PITarget_u0001_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(11, 1, 1));
        Observer.Observe('DocStream', Helper.Cell(11, 1, 2));
        Observer.Observe('ElemText', Helper.Cell(11, 1, 3));
        Observer.Observe('ElemStream', Helper.Cell(11, 1, 4));
        Observer.Observe('NodeText', Helper.Cell(11, 1, 5));
        Observer.Observe('NodeStream', Helper.Cell(11, 1, 6));
        Observer.Observe('DocOptText', Helper.Cell(11, 1, 7));
        Observer.Observe('DocOptStream', Helper.Cell(11, 1, 8));
        Observer.Observe('ChildNodes', Helper.Cell(11, 1, 9));
        Observer.Observe('InnerXml', Helper.Cell(11, 1, 10));
        Observer.Observe('TypedText', Helper.Cell(11, 1, 11));
        Observer.Expect('DocText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ElemText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ElemStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('NodeText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('NodeStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocOptText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocOptStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ChildNodes', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('InnerXml', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('TypedText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Verify();
    end;

    [Test]
    procedure PITarget_u0009_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(11, 9, 1));
        Observer.Observe('DocStream', Helper.Cell(11, 9, 2));
        Observer.Observe('ElemText', Helper.Cell(11, 9, 3));
        Observer.Observe('ElemStream', Helper.Cell(11, 9, 4));
        Observer.Observe('NodeText', Helper.Cell(11, 9, 5));
        Observer.Observe('NodeStream', Helper.Cell(11, 9, 6));
        Observer.Observe('DocOptText', Helper.Cell(11, 9, 7));
        Observer.Observe('DocOptStream', Helper.Cell(11, 9, 8));
        Observer.Observe('ChildNodes', Helper.Cell(11, 9, 9));
        Observer.Observe('InnerXml', Helper.Cell(11, 9, 10));
        Observer.Observe('TypedText', Helper.Cell(11, 9, 11));
        Observer.Expect('DocText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ElemText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ElemStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('NodeText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('NodeStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocOptText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('DocOptStream', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('ChildNodes', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('InnerXml', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('TypedText', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Verify();
    end;

    [Test]
    procedure NamespaceUri_u0001_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(12, 1, 1));
        Observer.Observe('DocStream', Helper.Cell(12, 1, 2));
        Observer.Observe('ElemText', Helper.Cell(12, 1, 3));
        Observer.Observe('ElemStream', Helper.Cell(12, 1, 4));
        Observer.Observe('NodeText', Helper.Cell(12, 1, 5));
        Observer.Observe('NodeStream', Helper.Cell(12, 1, 6));
        Observer.Observe('DocOptText', Helper.Cell(12, 1, 7));
        Observer.Observe('DocOptStream', Helper.Cell(12, 1, 8));
        Observer.Observe('ChildNodes', Helper.Cell(12, 1, 9));
        Observer.Observe('InnerXml', Helper.Cell(12, 1, 10));
        Observer.Observe('TypedText', Helper.Cell(12, 1, 11));
        Observer.Expect('DocText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Expect('ElemText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('ElemStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a xmlns="');
        Observer.Expect('NodeText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('NodeStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a xmlns="');
        Observer.Expect('DocOptText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('DocOptStream', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Expect('ChildNodes', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('InnerXml', 'ok ');
        Observer.Expect('TypedText', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Verify();
    end;

    [Test]
    procedure NamespaceUri_u0009_AllPaths()
    begin
        Observer.Observe('DocText', Helper.Cell(12, 9, 1));
        Observer.Observe('DocStream', Helper.Cell(12, 9, 2));
        Observer.Observe('ElemText', Helper.Cell(12, 9, 3));
        Observer.Observe('ElemStream', Helper.Cell(12, 9, 4));
        Observer.Observe('NodeText', Helper.Cell(12, 9, 5));
        Observer.Observe('NodeStream', Helper.Cell(12, 9, 6));
        Observer.Observe('DocOptText', Helper.Cell(12, 9, 7));
        Observer.Observe('DocOptStream', Helper.Cell(12, 9, 8));
        Observer.Observe('ChildNodes', Helper.Cell(12, 9, 9));
        Observer.Observe('InnerXml', Helper.Cell(12, 9, 10));
        Observer.Observe('TypedText', Helper.Cell(12, 9, 11));
        Observer.Expect('DocText', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a xmlns="x&#x9;y" />');
        Observer.Expect('DocStream', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="x&#x9;y" />');
        Observer.Expect('ElemText', 'ok <a xmlns="x&#x9;y" />');
        Observer.Expect('ElemStream', 'ok \xEF\xBB\xBF<a xmlns="x&#x9;y" />');
        Observer.Expect('NodeText', 'ok <a xmlns="x&#x9;y" />');
        Observer.Expect('NodeStream', 'ok \xEF\xBB\xBF<a xmlns="x&#x9;y" />');
        Observer.Expect('DocOptText', 'ok <?xml version="1.0" encoding="utf-16"?><a xmlns="x&#x9;y" />');
        Observer.Expect('DocOptStream', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="x&#x9;y" />');
        Observer.Expect('ChildNodes', 'ok <a xmlns="x&#x9;y" />|');
        Observer.Expect('InnerXml', 'ok ');
        Observer.Expect('TypedText', 'ok <a xmlns="x&#x9;y" />');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocOptText_TextOverwritesFromStart()
    begin
        Initialize();
        Observer.Observe('Nothing', NextStep(1, 0));
        Observer.Observe('CopyZero', NextStep(1, 1));
        Observer.Observe('UnassignedNode', NextStep(1, 2));
        Observer.Observe('WriteText', NextStep(1, 3));
        Observer.Observe('WriteEmptyText', NextStep(1, 4));
        Observer.Expect('Nothing', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('CopyZero', 'first Argument; next ok copied Yes; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('UnassignedNode', 'first Argument; next code=NotInitialized text=Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('WriteText', 'first Argument; next ok; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('WriteEmptyText', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocOptText_XmlOverwritesFromStart()
    begin
        Initialize();
        Observer.Observe('DocOpt', NextStep(1, 5));
        Observer.Observe('Doc', NextStep(1, 6));
        Observer.Observe('CopyAll', NextStep(1, 7));
        Observer.Observe('NewOutStream', NextStep(1, 8));
        Observer.Observe('NewOutStreamText', NextStep(1, 9));
        Observer.Expect('DocOpt', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />');
        Observer.Expect('Doc', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />');
        Observer.Expect('CopyAll', 'first Argument; next ok; blob copy');
        Observer.Expect('NewOutStream', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('NewOutStreamText', 'first Argument; next ok; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocOptText_RepeatedAndChainedWrites()
    begin
        Initialize();
        Observer.Observe('ReadThenCopy', NextStep(1, 10));
        Observer.Observe('SameAgain', NextStep(1, 11));
        Observer.Observe('Element', NextStep(1, 12));
        Observer.Observe('TextThenDocOpt', NextStep(1, 13));
        Observer.Observe('TextThenText', NextStep(1, 14));
        Observer.Expect('ReadThenCopy', 'first Argument; next ok read \u00D9\u2039\u008F<?; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('SameAgain', 'first Argument; next code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('Element', 'first Argument; next ok; blob \xEF\xBB\xBF<b /> version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('TextThenDocOpt', 'first Argument; next ok; blob t<?xml version="1.0" encoding="utf-8"?><b />');
        Observer.Expect('TextThenText', 'first Argument; next ok; blob tu\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocOptText_OtherWritesOverwriteFromStart()
    begin
        Initialize();
        Observer.Observe('LineBreak', NextStep(1, 15));
        Observer.Observe('WriteBinary', NextStep(1, 16));
        Observer.Observe('Json', NextStep(1, 17));
        Observer.Observe('CopyEmpty', NextStep(1, 18));
        Observer.Observe('ReadThenText', NextStep(1, 19));
        Observer.Observe('ClearOutStream', NextStep(1, 20));
        Observer.Expect('LineBreak', 'first Argument; next ok; blob \x0D\x0A\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('WriteBinary', 'first Argument; next ok; blob t\x00\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('Json', 'first Argument; next ok; blob {}\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('CopyEmpty', 'first Argument; next ok; blob ');
        Observer.Expect('ReadThenText', 'first Argument; next ok read \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('ClearOutStream', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocNamespace_TextOverwritesFromStart()
    begin
        Initialize();
        Observer.Observe('Nothing', NextStep(2, 0));
        Observer.Observe('CopyZero', NextStep(2, 1));
        Observer.Observe('UnassignedNode', NextStep(2, 2));
        Observer.Observe('WriteText', NextStep(2, 3));
        Observer.Observe('WriteEmptyText', NextStep(2, 4));
        Observer.Expect('Nothing', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Expect('CopyZero', 'first Argument; next ok copied Yes; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Expect('UnassignedNode', 'first Argument; next code=NotInitialized text=Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Expect('WriteText', 'first Argument; next ok; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Expect('WriteEmptyText', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocNamespace_XmlOverwritesFromStart()
    begin
        Initialize();
        Observer.Observe('DocOpt', NextStep(2, 5));
        Observer.Observe('Doc', NextStep(2, 6));
        Observer.Observe('CopyAll', NextStep(2, 7));
        Observer.Observe('NewOutStream', NextStep(2, 8));
        Observer.Observe('NewOutStreamText', NextStep(2, 9));
        Observer.Expect('DocOpt', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />xmlns="');
        Observer.Expect('Doc', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />lns="');
        Observer.Expect('CopyAll', 'first Argument; next ok; blob copy');
        Observer.Expect('NewOutStream', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Expect('NewOutStreamText', 'first Argument; next ok; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocNamespace_RepeatedAndChainedWrites()
    begin
        Initialize();
        Observer.Observe('ReadThenCopy', NextStep(2, 10));
        Observer.Observe('SameAgain', NextStep(2, 11));
        Observer.Observe('Element', NextStep(2, 12));
        Observer.Observe('TextThenDocOpt', NextStep(2, 13));
        Observer.Observe('TextThenText', NextStep(2, 14));
        Observer.Expect('ReadThenCopy', 'first Argument; next ok read \u00D9\u2039\u008F<?; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Expect('SameAgain', 'first Argument; next code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Expect('Element', 'first Argument; next ok; blob \xEF\xBB\xBF<b /> version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Expect('TextThenDocOpt', 'first Argument; next ok; blob t<?xml version="1.0" encoding="utf-8"?><b />a xmlns="');
        Observer.Expect('TextThenText', 'first Argument; next ok; blob tu\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocNamespace_OtherWritesOverwriteFromStart()
    begin
        Initialize();
        Observer.Observe('LineBreak', NextStep(2, 15));
        Observer.Observe('WriteBinary', NextStep(2, 16));
        Observer.Observe('Json', NextStep(2, 17));
        Observer.Observe('CopyEmpty', NextStep(2, 18));
        Observer.Observe('ReadThenText', NextStep(2, 19));
        Observer.Observe('ClearOutStream', NextStep(2, 20));
        Observer.Expect('LineBreak', 'first Argument; next ok; blob \x0D\x0A\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Expect('WriteBinary', 'first Argument; next ok; blob t\x00\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Expect('Json', 'first Argument; next ok; blob {}\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Expect('CopyEmpty', 'first Argument; next ok; blob ');
        Observer.Expect('ReadThenText', 'first Argument; next ok read \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Expect('ClearOutStream', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocText_TextOverwritesFromStart()
    begin
        Initialize();
        Observer.Observe('Nothing', NextStep(3, 0));
        Observer.Observe('CopyZero', NextStep(3, 1));
        Observer.Observe('UnassignedNode', NextStep(3, 2));
        Observer.Observe('WriteText', NextStep(3, 3));
        Observer.Observe('WriteEmptyText', NextStep(3, 4));
        Observer.Expect('Nothing', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('CopyZero', 'first Argument; next ok copied Yes; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('UnassignedNode', 'first Argument; next code=NotInitialized text=Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('WriteText', 'first Argument; next ok; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('WriteEmptyText', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocText_XmlOverwritesFromStart()
    begin
        Initialize();
        Observer.Observe('DocOpt', NextStep(3, 5));
        Observer.Observe('Doc', NextStep(3, 6));
        Observer.Observe('CopyAll', NextStep(3, 7));
        Observer.Observe('NewOutStream', NextStep(3, 8));
        Observer.Observe('NewOutStreamText', NextStep(3, 9));
        Observer.Expect('DocOpt', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />');
        Observer.Expect('Doc', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />');
        Observer.Expect('CopyAll', 'first Argument; next ok; blob copy');
        Observer.Expect('NewOutStream', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('NewOutStreamText', 'first Argument; next ok; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocText_RepeatedAndChainedWrites()
    begin
        Initialize();
        Observer.Observe('ReadThenCopy', NextStep(3, 10));
        Observer.Observe('SameAgain', NextStep(3, 11));
        Observer.Observe('Element', NextStep(3, 12));
        Observer.Observe('TextThenDocOpt', NextStep(3, 13));
        Observer.Observe('TextThenText', NextStep(3, 14));
        Observer.Expect('ReadThenCopy', 'first Argument; next ok read \u00D9\u2039\u008F<?; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('SameAgain', 'first Argument; next code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('Element', 'first Argument; next ok; blob \xEF\xBB\xBF<b /> version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('TextThenDocOpt', 'first Argument; next ok; blob t<?xml version="1.0" encoding="utf-8"?><b />a>');
        Observer.Expect('TextThenText', 'first Argument; next ok; blob tu\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocText_OtherWritesOverwriteFromStart()
    begin
        Initialize();
        Observer.Observe('LineBreak', NextStep(3, 15));
        Observer.Observe('WriteBinary', NextStep(3, 16));
        Observer.Observe('Json', NextStep(3, 17));
        Observer.Observe('CopyEmpty', NextStep(3, 18));
        Observer.Observe('ReadThenText', NextStep(3, 19));
        Observer.Observe('ClearOutStream', NextStep(3, 20));
        Observer.Expect('LineBreak', 'first Argument; next ok; blob \x0D\x0A\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('WriteBinary', 'first Argument; next ok; blob t\x00\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('Json', 'first Argument; next ok; blob {}\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('CopyEmpty', 'first Argument; next ok; blob ');
        Observer.Expect('ReadThenText', 'first Argument; next ok read \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('ClearOutStream', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocOptNamespace_TextOverwritesFromStart()
    begin
        Initialize();
        Observer.Observe('Nothing', NextStep(4, 0));
        Observer.Observe('CopyZero', NextStep(4, 1));
        Observer.Observe('UnassignedNode', NextStep(4, 2));
        Observer.Observe('WriteText', NextStep(4, 3));
        Observer.Observe('WriteEmptyText', NextStep(4, 4));
        Observer.Expect('Nothing', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Expect('CopyZero', 'first Argument; next ok copied Yes; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Expect('UnassignedNode', 'first Argument; next code=NotInitialized text=Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Expect('WriteText', 'first Argument; next ok; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Expect('WriteEmptyText', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocOptNamespace_XmlOverwritesFromStart()
    begin
        Initialize();
        Observer.Observe('DocOpt', NextStep(4, 5));
        Observer.Observe('Doc', NextStep(4, 6));
        Observer.Observe('CopyAll', NextStep(4, 7));
        Observer.Observe('NewOutStream', NextStep(4, 8));
        Observer.Observe('NewOutStreamText', NextStep(4, 9));
        Observer.Expect('DocOpt', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />lns="');
        Observer.Expect('Doc', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />s="');
        Observer.Expect('CopyAll', 'first Argument; next ok; blob copy');
        Observer.Expect('NewOutStream', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Expect('NewOutStreamText', 'first Argument; next ok; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocOptNamespace_RepeatedAndChainedWrites()
    begin
        Initialize();
        Observer.Observe('ReadThenCopy', NextStep(4, 10));
        Observer.Observe('SameAgain', NextStep(4, 11));
        Observer.Observe('Element', NextStep(4, 12));
        Observer.Observe('TextThenDocOpt', NextStep(4, 13));
        Observer.Observe('TextThenText', NextStep(4, 14));
        Observer.Expect('ReadThenCopy', 'first Argument; next ok read \u00D9\u2039\u008F<?; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Expect('SameAgain', 'first Argument; next code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Expect('Element', 'first Argument; next ok; blob \xEF\xBB\xBF<b /> version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Expect('TextThenDocOpt', 'first Argument; next ok; blob t<?xml version="1.0" encoding="utf-8"?><b />xmlns="');
        Observer.Expect('TextThenText', 'first Argument; next ok; blob tu\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedDocOptNamespace_OtherWritesOverwriteFromStart()
    begin
        Initialize();
        Observer.Observe('LineBreak', NextStep(4, 15));
        Observer.Observe('WriteBinary', NextStep(4, 16));
        Observer.Observe('Json', NextStep(4, 17));
        Observer.Observe('CopyEmpty', NextStep(4, 18));
        Observer.Observe('ReadThenText', NextStep(4, 19));
        Observer.Observe('ClearOutStream', NextStep(4, 20));
        Observer.Expect('LineBreak', 'first Argument; next ok; blob \x0D\x0A\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Expect('WriteBinary', 'first Argument; next ok; blob t\x00\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Expect('Json', 'first Argument; next ok; blob {}\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Expect('CopyEmpty', 'first Argument; next ok; blob ');
        Observer.Expect('ReadThenText', 'first Argument; next ok read \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Expect('ClearOutStream', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a xmlns="');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemText_TextOverwritesFromStart()
    begin
        Initialize();
        Observer.Observe('Nothing', NextStep(5, 0));
        Observer.Observe('CopyZero', NextStep(5, 1));
        Observer.Observe('UnassignedNode', NextStep(5, 2));
        Observer.Observe('WriteText', NextStep(5, 3));
        Observer.Observe('WriteEmptyText', NextStep(5, 4));
        Observer.Expect('Nothing', 'first Argument; next ok; blob \xEF\xBB\xBF<a>');
        Observer.Expect('CopyZero', 'first Argument; next ok copied Yes; blob \xEF\xBB\xBF<a>');
        Observer.Expect('UnassignedNode', 'first Argument; next code=NotInitialized text=Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.; blob \xEF\xBB\xBF<a>');
        Observer.Expect('WriteText', 'first Argument; next ok; blob t\xBB\xBF<a>');
        Observer.Expect('WriteEmptyText', 'first Argument; next ok; blob \xEF\xBB\xBF<a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemText_XmlOverwritesFromStart()
    begin
        Initialize();
        Observer.Observe('DocOpt', NextStep(5, 5));
        Observer.Observe('Doc', NextStep(5, 6));
        Observer.Observe('CopyAll', NextStep(5, 7));
        Observer.Observe('NewOutStream', NextStep(5, 8));
        Observer.Observe('NewOutStreamText', NextStep(5, 9));
        Observer.Expect('DocOpt', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />');
        Observer.Expect('Doc', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />');
        Observer.Expect('CopyAll', 'first Argument; next ok; blob copy');
        Observer.Expect('NewOutStream', 'first Argument; next ok; blob \xEF\xBB\xBF<a>');
        Observer.Expect('NewOutStreamText', 'first Argument; next ok; blob t\xBB\xBF<a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemText_RepeatedAndChainedWrites()
    begin
        Initialize();
        Observer.Observe('ReadThenCopy', NextStep(5, 10));
        Observer.Observe('SameAgain', NextStep(5, 11));
        Observer.Observe('Element', NextStep(5, 12));
        Observer.Observe('TextThenDocOpt', NextStep(5, 13));
        Observer.Observe('TextThenText', NextStep(5, 14));
        Observer.Expect('ReadThenCopy', 'first Argument; next ok read \u00D9\u2039\u008F<a; blob \xEF\xBB\xBF<a>\xEF\xBB\xBF<a>');
        Observer.Expect('SameAgain', 'first Argument; next code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.; blob \xEF\xBB\xBF<a>');
        Observer.Expect('Element', 'first Argument; next ok; blob \xEF\xBB\xBF<b />');
        Observer.Expect('TextThenDocOpt', 'first Argument; next ok; blob t<?xml version="1.0" encoding="utf-8"?><b />');
        Observer.Expect('TextThenText', 'first Argument; next ok; blob tu\xBF<a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedElemText_OtherWritesOverwriteFromStart()
    begin
        Initialize();
        Observer.Observe('LineBreak', NextStep(5, 15));
        Observer.Observe('WriteBinary', NextStep(5, 16));
        Observer.Observe('Json', NextStep(5, 17));
        Observer.Observe('CopyEmpty', NextStep(5, 18));
        Observer.Observe('ReadThenText', NextStep(5, 19));
        Observer.Observe('ClearOutStream', NextStep(5, 20));
        Observer.Expect('LineBreak', 'first Argument; next ok; blob \x0D\x0A\xBF<a>');
        Observer.Expect('WriteBinary', 'first Argument; next ok; blob t\x00\xBF<a>');
        Observer.Expect('Json', 'first Argument; next ok; blob {}\xBF<a>');
        Observer.Expect('CopyEmpty', 'first Argument; next ok; blob ');
        Observer.Expect('ReadThenText', 'first Argument; next ok read \xEF\xBB\xBF<a>; blob t\xBB\xBF<a>');
        Observer.Expect('ClearOutStream', 'first Argument; next ok; blob \xEF\xBB\xBF<a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedTextNode_TextOverwritesFromStart()
    begin
        Initialize();
        Observer.Observe('Nothing', NextStep(6, 0));
        Observer.Observe('CopyZero', NextStep(6, 1));
        Observer.Observe('UnassignedNode', NextStep(6, 2));
        Observer.Observe('WriteText', NextStep(6, 3));
        Observer.Observe('WriteEmptyText', NextStep(6, 4));
        Observer.Expect('Nothing', 'first Argument; next ok; blob \xEF\xBB\xBF');
        Observer.Expect('CopyZero', 'first Argument; next ok copied Yes; blob \xEF\xBB\xBF');
        Observer.Expect('UnassignedNode', 'first Argument; next code=NotInitialized text=Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.; blob \xEF\xBB\xBF');
        Observer.Expect('WriteText', 'first Argument; next ok; blob t\xBB\xBF');
        Observer.Expect('WriteEmptyText', 'first Argument; next ok; blob \xEF\xBB\xBF');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedTextNode_XmlOverwritesFromStart()
    begin
        Initialize();
        Observer.Observe('DocOpt', NextStep(6, 5));
        Observer.Observe('Doc', NextStep(6, 6));
        Observer.Observe('CopyAll', NextStep(6, 7));
        Observer.Observe('NewOutStream', NextStep(6, 8));
        Observer.Observe('NewOutStreamText', NextStep(6, 9));
        Observer.Expect('DocOpt', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />');
        Observer.Expect('Doc', 'first Argument; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />');
        Observer.Expect('CopyAll', 'first Argument; next ok; blob copy');
        Observer.Expect('NewOutStream', 'first Argument; next ok; blob \xEF\xBB\xBF');
        Observer.Expect('NewOutStreamText', 'first Argument; next ok; blob t\xBB\xBF');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedTextNode_RepeatedAndChainedWrites()
    begin
        Initialize();
        Observer.Observe('ReadThenCopy', NextStep(6, 10));
        Observer.Observe('SameAgain', NextStep(6, 11));
        Observer.Observe('Element', NextStep(6, 12));
        Observer.Observe('TextThenDocOpt', NextStep(6, 13));
        Observer.Observe('TextThenText', NextStep(6, 14));
        Observer.Expect('ReadThenCopy', 'first Argument; next ok read \u00D9\u2039\u008F; blob \xEF\xBB\xBF\xEF\xBB\xBF');
        Observer.Expect('SameAgain', 'first Argument; next code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.; blob \xEF\xBB\xBF');
        Observer.Expect('Element', 'first Argument; next ok; blob \xEF\xBB\xBF<b />');
        Observer.Expect('TextThenDocOpt', 'first Argument; next ok; blob t<?xml version="1.0" encoding="utf-8"?><b />');
        Observer.Expect('TextThenText', 'first Argument; next ok; blob tu\xBF');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_StoppedTextNode_OtherWritesOverwriteFromStart()
    begin
        Initialize();
        Observer.Observe('LineBreak', NextStep(6, 15));
        Observer.Observe('WriteBinary', NextStep(6, 16));
        Observer.Observe('Json', NextStep(6, 17));
        Observer.Observe('CopyEmpty', NextStep(6, 18));
        Observer.Observe('ReadThenText', NextStep(6, 19));
        Observer.Observe('ClearOutStream', NextStep(6, 20));
        Observer.Expect('LineBreak', 'first Argument; next ok; blob \x0D\x0A\xBF');
        Observer.Expect('WriteBinary', 'first Argument; next ok; blob t\x00\xBF');
        Observer.Expect('Json', 'first Argument; next ok; blob {}\xBF');
        Observer.Expect('CopyEmpty', 'first Argument; next ok; blob ');
        Observer.Expect('ReadThenText', 'first Argument; next ok read \xEF\xBB\xBF; blob t\xBB\xBF');
        Observer.Expect('ClearOutStream', 'first Argument; next ok; blob \xEF\xBB\xBF');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_ValidDocOpt_TextOverwritesFromStart()
    begin
        Initialize();
        Observer.Observe('Nothing', NextStep(7, 0));
        Observer.Observe('CopyZero', NextStep(7, 1));
        Observer.Observe('UnassignedNode', NextStep(7, 2));
        Observer.Observe('WriteText', NextStep(7, 3));
        Observer.Observe('WriteEmptyText', NextStep(7, 4));
        Observer.Expect('Nothing', 'first ok; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Expect('CopyZero', 'first ok; next ok copied Yes; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Expect('UnassignedNode', 'first ok; next code=NotInitialized text=Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Expect('WriteText', 'first ok; next ok; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Expect('WriteEmptyText', 'first ok; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_ValidDocOpt_XmlOverwritesFromStart()
    begin
        Initialize();
        Observer.Observe('DocOpt', NextStep(7, 5));
        Observer.Observe('Doc', NextStep(7, 6));
        Observer.Observe('CopyAll', NextStep(7, 7));
        Observer.Observe('NewOutStream', NextStep(7, 8));
        Observer.Observe('NewOutStreamText', NextStep(7, 9));
        Observer.Expect('DocOpt', 'first ok; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b /></a>');
        Observer.Expect('Doc', 'first ok; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b />a>');
        Observer.Expect('CopyAll', 'first ok; next ok; blob copy');
        Observer.Expect('NewOutStream', 'first ok; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Expect('NewOutStreamText', 'first ok; next ok; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_ValidDocOpt_RepeatedAndChainedWrites()
    begin
        Initialize();
        Observer.Observe('ReadThenCopy', NextStep(7, 10));
        Observer.Observe('SameAgain', NextStep(7, 11));
        Observer.Observe('Element', NextStep(7, 12));
        Observer.Observe('TextThenDocOpt', NextStep(7, 13));
        Observer.Observe('TextThenText', NextStep(7, 14));
        Observer.Expect('ReadThenCopy', 'first ok; next ok read \u00D9\u2039\u008F<?; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Expect('SameAgain', 'first ok; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Expect('Element', 'first ok; next ok; blob \xEF\xBB\xBF<b /> version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Expect('TextThenDocOpt', 'first ok; next ok; blob t<?xml version="1.0" encoding="utf-8"?><b />xy</a>');
        Observer.Expect('TextThenText', 'first ok; next ok; blob tu\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_ValidDocOpt_OtherWritesOverwriteFromStart()
    begin
        Initialize();
        Observer.Observe('LineBreak', NextStep(7, 15));
        Observer.Observe('WriteBinary', NextStep(7, 16));
        Observer.Observe('Json', NextStep(7, 17));
        Observer.Observe('CopyEmpty', NextStep(7, 18));
        Observer.Observe('ReadThenText', NextStep(7, 19));
        Observer.Observe('ClearOutStream', NextStep(7, 20));
        Observer.Expect('LineBreak', 'first ok; next ok; blob \x0D\x0A\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Expect('WriteBinary', 'first ok; next ok; blob t\x00\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Expect('Json', 'first ok; next ok; blob {}\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Expect('CopyEmpty', 'first ok; next ok; blob ');
        Observer.Expect('ReadThenText', 'first ok; next ok read \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Expect('ClearOutStream', 'first ok; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>xy</a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_ValidDoc_TextOverwritesFromStart()
    begin
        Initialize();
        Observer.Observe('Nothing', NextStep(8, 0));
        Observer.Observe('CopyZero', NextStep(8, 1));
        Observer.Observe('UnassignedNode', NextStep(8, 2));
        Observer.Observe('WriteText', NextStep(8, 3));
        Observer.Observe('WriteEmptyText', NextStep(8, 4));
        Observer.Expect('Nothing', 'first ok; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Expect('CopyZero', 'first ok; next ok copied Yes; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Expect('UnassignedNode', 'first ok; next code=NotInitialized text=Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Expect('WriteText', 'first ok; next ok; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Expect('WriteEmptyText', 'first ok; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_ValidDoc_XmlOverwritesFromStart()
    begin
        Initialize();
        Observer.Observe('DocOpt', NextStep(8, 5));
        Observer.Observe('Doc', NextStep(8, 6));
        Observer.Observe('CopyAll', NextStep(8, 7));
        Observer.Observe('NewOutStream', NextStep(8, 8));
        Observer.Observe('NewOutStreamText', NextStep(8, 9));
        Observer.Expect('DocOpt', 'first ok; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><b />xy</a>');
        Observer.Expect('Doc', 'first ok; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<b /></a>');
        Observer.Expect('CopyAll', 'first ok; next ok; blob copy');
        Observer.Expect('NewOutStream', 'first ok; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Expect('NewOutStreamText', 'first ok; next ok; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_ValidDoc_RepeatedAndChainedWrites()
    begin
        Initialize();
        Observer.Observe('ReadThenCopy', NextStep(8, 10));
        Observer.Observe('SameAgain', NextStep(8, 11));
        Observer.Observe('Element', NextStep(8, 12));
        Observer.Observe('TextThenDocOpt', NextStep(8, 13));
        Observer.Observe('TextThenText', NextStep(8, 14));
        Observer.Expect('ReadThenCopy', 'first ok; next ok read \u00D9\u2039\u008F<?; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Expect('SameAgain', 'first ok; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Expect('Element', 'first ok; next ok; blob \xEF\xBB\xBF<b /> version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Expect('TextThenDocOpt', 'first ok; next ok; blob t<?xml version="1.0" encoding="utf-8"?><b />a>xy</a>');
        Observer.Expect('TextThenText', 'first ok; next ok; blob tu\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Verify();
    end;

    [Test]
    procedure OutStream_AfterWriteTo_ValidDoc_OtherWritesOverwriteFromStart()
    begin
        Initialize();
        Observer.Observe('LineBreak', NextStep(8, 15));
        Observer.Observe('WriteBinary', NextStep(8, 16));
        Observer.Observe('Json', NextStep(8, 17));
        Observer.Observe('CopyEmpty', NextStep(8, 18));
        Observer.Observe('ReadThenText', NextStep(8, 19));
        Observer.Observe('ClearOutStream', NextStep(8, 20));
        Observer.Expect('LineBreak', 'first ok; next ok; blob \x0D\x0A\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Expect('WriteBinary', 'first ok; next ok; blob t\x00\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Expect('Json', 'first ok; next ok; blob {}\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Expect('CopyEmpty', 'first ok; next ok; blob ');
        Observer.Expect('ReadThenText', 'first ok; next ok read \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>; blob t\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Expect('ClearOutStream', 'first ok; next ok; blob \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>xy</a>');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Cleanup: Codeunit "ALTFixtureCleanup";
    begin
        Cleanup.Initialize();
    end;

    // First writes to an OutStream on an empty Blob on the way Kind, then takes the next step on the same OutStream, and reads the Blob
    // through an InStream created last. 1 to 6 stop at U+0001, 7 and 8 are valid documents.
    local procedure NextStep(Kind: Integer; Step: Integer): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Result: Text;
        Note: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        if TryFirstWrite(Kind, OutS) then
            Result := 'first ok; '
        else
            Result := 'first ' + GetLastErrorCode() + '; ';
        ClearLastError();
        if TryNextStep(Kind, Step, TempBlob, OutS, Note) then
            Result += 'next ok' + Note
        else
            Result += 'next code=' + GetLastErrorCode() + ' text=' + Helper.FirstLine(GetLastErrorText()) + Note;
        exit(Result + '; blob ' + BlobBytes(TempBlob));
    end;

    [TryFunction]
    local procedure TryFirstWrite(Kind: Integer; var OutS: OutStream)
    begin
        FirstWrite(Kind, OutS);
    end;

    local procedure FirstWrite(Kind: Integer; var OutS: OutStream)
    var
        Doc: XmlDocument;
        Root: XmlElement;
        Node: XmlNode;
        Opt: XmlWriteOptions;
        Bad: Text;
    begin
        Bad := 'x' + Helper.Ch(1) + 'y';
        Opt.PreserveWhitespace(true);
        case Kind of
            1, 3, 5, 6:
                Helper.Build(2, Bad, Doc);
            2, 4:
                Helper.Build(12, Bad, Doc);
            7, 8:
                Helper.Build(2, 'xy', Doc);
        end;
        Doc.GetRoot(Root);
        case Kind of
            1, 4, 7:
                Doc.WriteTo(Opt, OutS);
            2, 3, 8:
                Doc.WriteTo(OutS);
            5:
                Root.WriteTo(OutS);
            6:
                begin
                    Helper.BadNode(2, Doc, Node);
                    Node.WriteTo(OutS);
                end;
        end;
    end;

    [TryFunction]
    local procedure TryNextStep(Kind: Integer; Step: Integer; var TempBlob: Codeunit "Temp Blob"; var OutS: OutStream; var Note: Text)
    var
        OtherBlob: Codeunit "Temp Blob";
        Doc: XmlDocument;
        NoNode: XmlNode;
        Opt: XmlWriteOptions;
        Json: JsonObject;
        OtherOutS: OutStream;
        InS: InStream;
        Part: Text;
    begin
        Opt.PreserveWhitespace(true);
        Doc := XmlDocument.Create();
        Doc.Add(XmlElement.Create('b'));
        if Step <> 18 then begin
            OtherBlob.CreateOutStream(OtherOutS);
            OtherOutS.WriteText('copy');
        end;
        case Step of
            1:
                begin
                    OtherBlob.CreateInStream(InS);
                    Note := ' copied ' + Format(CopyStream(OutS, InS, 0));
                end;
            2:
                NoNode.WriteTo(OutS);
            3:
                OutS.WriteText('t');
            4:
                OutS.WriteText('');
            5:
                Doc.WriteTo(Opt, OutS);
            6:
                Doc.WriteTo(OutS);
            7, 18:
                begin
                    OtherBlob.CreateInStream(InS);
                    CopyStream(OutS, InS);
                end;
            8:
                TempBlob.CreateOutStream(OtherOutS);
            9:
                begin
                    TempBlob.CreateOutStream(OtherOutS);
                    OtherOutS.WriteText('t');
                end;
            10:
                begin
                    TempBlob.CreateInStream(InS);
                    InS.ReadText(Part, 5);
                    Note := ' read ' + Helper.Esc(Part);
                    CopyStream(OutS, InS);
                end;
            11:
                FirstWrite(Kind, OutS);
            12:
                XmlElement.Create('b').WriteTo(OutS);
            13:
                begin
                    OutS.WriteText('t');
                    Doc.WriteTo(Opt, OutS);
                end;
            14:
                begin
                    OutS.WriteText('t');
                    OutS.WriteText('u');
                end;
            15:
                OutS.WriteText();
            16:
                OutS.Write('t');
            17:
                Json.WriteTo(OutS);
            19:
                begin
                    Note := ' read ' + BlobBytes(TempBlob);
                    OutS.WriteText('t');
                end;
            20:
                Clear(OutS);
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
