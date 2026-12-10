// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Xml Invalid Chars Helper (96920)
// Probe: measured on local BC 27.5, 28.5 and 29.0 service tiers (al-runner issue 10199); every literal asserted below is what those tiers produced. The corpus CI matrix checks the same versions.
// Facts: U+0001 and TAB at each location, written on every path: XmlDocument.WriteTo(Text / OutStream), with XmlWriteOptions PreserveWhitespace (Text / OutStream), XmlElement.WriteTo(Text / OutStream), XmlNode.WriteTo(Text / OutStream) of the node that holds the character, the WriteTo of its own type (XmlAttribute, XmlText, XmlComment, XmlCData, XmlProcessingInstruction), WriteTo of each node of XmlDocument.GetChildNodes, and XmlElement.InnerXml. Every WriteTo raises Argument for U+0001; an OutStream keeps the bytes written before the bad character. InnerXml does not raise: it writes U+0001 in text as &#x1; and keeps it raw in a comment, CDATA or processing instruction.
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
}
