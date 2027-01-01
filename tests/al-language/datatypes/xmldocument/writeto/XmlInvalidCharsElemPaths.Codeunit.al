// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Xml Invalid Chars Helper (96920)
// Probe: measured on local BC 27.5, 28.5 and 29.0 service tiers (al-runner issue 10199); every literal asserted below is what those tiers produced. The corpus CI matrix checks the same versions.
// Facts: element text with each character class, written on every path of Xml Invalid Chars Paths. Every WriteTo path raises Argument for every forbidden character and writes every allowed one. InnerXml writes the forbidden characters below U+D800 and U+FFFE/U+FFFF as character references (&#x1; ...). Not asserted: InnerXml of element text with a lone surrogate (U+D800 or U+DC00) fails the test with "Unexpected CLR exception thrown.: System.ArgumentException" that neither asserterror nor a TryFunction catches.
// Area of the XmlElement_InnerXml_* tests, written against a local BC 28.5.54976.60419 service tier: InnerXml of an element with more than one child or with a child element that
//   holds the character (43 content shapes, U+0001, U+001F, U+FFFE, TAB, LF and CR each). Facts: the character is written by the kind of node that holds it, whatever stands beside it
//   and however deep it is: a text writes U+0001, U+001F and U+FFFE as character references (&#x1;) and keeps TAB, LF and CR; a comment, CDATA or processing instruction
//   keeps every one of them raw; an attribute of a child or grandchild element, in a namespace or not, writes all of them as character references except TAB, which it keeps;
//   a namespace that InnerXml has to declare on that element (xmlns="urn:n", xmlns="") stands after the attribute.
//   The attribute writes the same beside a comment, CDATA, processing instruction or element, on two children, twice on one child, and on a child whose text holds the character too (these shapes: 28.5.54976.60484).
// BC versions: 27.5, 28.5, 29.0

codeunit 96923 "Xml Invalid Chars Elem Paths"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "Xml Invalid Chars Helper";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure ElemText_DocStream_Disallowed()
    begin
        Observer.Observe('u0001', Helper.Cell(1, 1, 2));
        Observer.Observe('u0008', Helper.Cell(1, 8, 2));
        Observer.Observe('u000B', Helper.Cell(1, 11, 2));
        Observer.Observe('u000C', Helper.Cell(1, 12, 2));
        Observer.Observe('u001F', Helper.Cell(1, 31, 2));
        Observer.Observe('uFFFE', Helper.Cell(1, 65534, 2));
        Observer.Observe('uFFFF', Helper.Cell(1, 65535, 2));
        Observer.Observe('uD800', Helper.Cell(1, 55296, 2));
        Observer.Observe('uDC00', Helper.Cell(1, 56320, 2));
        Observer.Expect('u0001', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('u0008', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('u000B', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('u000C', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('u001F', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('uFFFE', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('uFFFF', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('uD800', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Expect('uDC00', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_DocStream_Allowed()
    begin
        Observer.Observe('u0009', Helper.Cell(1, 9, 2));
        Observer.Observe('u000A', Helper.Cell(1, 10, 2));
        Observer.Observe('u000D', Helper.Cell(1, 13, 2));
        Observer.Observe('u007F', Helper.Cell(1, 127, 2));
        Observer.Observe('u0085', Helper.Cell(1, 133, 2));
        Observer.Observe('uD7FF', Helper.Cell(1, 55295, 2));
        Observer.Observe('uE000', Helper.Cell(1, 57344, 2));
        Observer.Observe('uFFFD', Helper.Cell(1, 65533, 2));
        Observer.Observe('pair', Helper.Cell(1, -1, 2));
        Observer.Expect('u0009', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>x\x09y</a>');
        Observer.Expect('u000A', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>x\x0D\x0Ay</a>');
        Observer.Expect('u000D', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>x\x0D\x0Ay</a>');
        Observer.Expect('u007F', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>x\x7Fy</a>');
        Observer.Expect('u0085', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>x\xC2\x85y</a>');
        Observer.Expect('uD7FF', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>x\xED\x9F\xBFy</a>');
        Observer.Expect('uE000', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>x\xEE\x80\x80y</a>');
        Observer.Expect('uFFFD', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>x\xEF\xBF\xBDy</a>');
        Observer.Expect('pair', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?>\x0D\x0A<a>x\xF0\x9F\x98\x80y</a>');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_ElemText_Disallowed()
    begin
        Observer.Observe('u0001', Helper.Cell(1, 1, 3));
        Observer.Observe('u0008', Helper.Cell(1, 8, 3));
        Observer.Observe('u000B', Helper.Cell(1, 11, 3));
        Observer.Observe('u000C', Helper.Cell(1, 12, 3));
        Observer.Observe('u001F', Helper.Cell(1, 31, 3));
        Observer.Observe('uFFFE', Helper.Cell(1, 65534, 3));
        Observer.Observe('uFFFF', Helper.Cell(1, 65535, 3));
        Observer.Observe('uD800', Helper.Cell(1, 55296, 3));
        Observer.Observe('uDC00', Helper.Cell(1, 56320, 3));
        Observer.Expect('u0001', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u0008', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u000B', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u000C', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u001F', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uFFFE', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uFFFF', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uD800', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uDC00', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_ElemText_Allowed()
    begin
        Observer.Observe('u0009', Helper.Cell(1, 9, 3));
        Observer.Observe('u000A', Helper.Cell(1, 10, 3));
        Observer.Observe('u000D', Helper.Cell(1, 13, 3));
        Observer.Observe('u007F', Helper.Cell(1, 127, 3));
        Observer.Observe('u0085', Helper.Cell(1, 133, 3));
        Observer.Observe('uD7FF', Helper.Cell(1, 55295, 3));
        Observer.Observe('uE000', Helper.Cell(1, 57344, 3));
        Observer.Observe('uFFFD', Helper.Cell(1, 65533, 3));
        Observer.Observe('pair', Helper.Cell(1, -1, 3));
        Observer.Expect('u0009', 'ok <a>x\u0009y</a>');
        Observer.Expect('u000A', 'ok <a>x\u000D\u000Ay</a>');
        Observer.Expect('u000D', 'ok <a>x\u000D\u000Ay</a>');
        Observer.Expect('u007F', 'ok <a>x\u007Fy</a>');
        Observer.Expect('u0085', 'ok <a>x\u0085y</a>');
        Observer.Expect('uD7FF', 'ok <a>x\uD7FFy</a>');
        Observer.Expect('uE000', 'ok <a>x\uE000y</a>');
        Observer.Expect('uFFFD', 'ok <a>x\uFFFDy</a>');
        Observer.Expect('pair', 'ok <a>x\uD83D\uDE00y</a>');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_ElemStream_Disallowed()
    begin
        Observer.Observe('u0001', Helper.Cell(1, 1, 4));
        Observer.Observe('u0008', Helper.Cell(1, 8, 4));
        Observer.Observe('u000B', Helper.Cell(1, 11, 4));
        Observer.Observe('u000C', Helper.Cell(1, 12, 4));
        Observer.Observe('u001F', Helper.Cell(1, 31, 4));
        Observer.Observe('uFFFE', Helper.Cell(1, 65534, 4));
        Observer.Observe('uFFFF', Helper.Cell(1, 65535, 4));
        Observer.Observe('uD800', Helper.Cell(1, 55296, 4));
        Observer.Observe('uDC00', Helper.Cell(1, 56320, 4));
        Observer.Expect('u0001', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('u0008', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('u000B', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('u000C', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('u001F', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('uFFFE', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('uFFFF', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('uD800', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('uDC00', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_ElemStream_Allowed()
    begin
        Observer.Observe('u0009', Helper.Cell(1, 9, 4));
        Observer.Observe('u000A', Helper.Cell(1, 10, 4));
        Observer.Observe('u000D', Helper.Cell(1, 13, 4));
        Observer.Observe('u007F', Helper.Cell(1, 127, 4));
        Observer.Observe('u0085', Helper.Cell(1, 133, 4));
        Observer.Observe('uD7FF', Helper.Cell(1, 55295, 4));
        Observer.Observe('uE000', Helper.Cell(1, 57344, 4));
        Observer.Observe('uFFFD', Helper.Cell(1, 65533, 4));
        Observer.Observe('pair', Helper.Cell(1, -1, 4));
        Observer.Expect('u0009', 'ok \xEF\xBB\xBF<a>x\x09y</a>');
        Observer.Expect('u000A', 'ok \xEF\xBB\xBF<a>x\x0D\x0Ay</a>');
        Observer.Expect('u000D', 'ok \xEF\xBB\xBF<a>x\x0D\x0Ay</a>');
        Observer.Expect('u007F', 'ok \xEF\xBB\xBF<a>x\x7Fy</a>');
        Observer.Expect('u0085', 'ok \xEF\xBB\xBF<a>x\xC2\x85y</a>');
        Observer.Expect('uD7FF', 'ok \xEF\xBB\xBF<a>x\xED\x9F\xBFy</a>');
        Observer.Expect('uE000', 'ok \xEF\xBB\xBF<a>x\xEE\x80\x80y</a>');
        Observer.Expect('uFFFD', 'ok \xEF\xBB\xBF<a>x\xEF\xBF\xBDy</a>');
        Observer.Expect('pair', 'ok \xEF\xBB\xBF<a>x\xF0\x9F\x98\x80y</a>');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_NodeText_Disallowed()
    begin
        Observer.Observe('u0001', Helper.Cell(1, 1, 5));
        Observer.Observe('u0008', Helper.Cell(1, 8, 5));
        Observer.Observe('u000B', Helper.Cell(1, 11, 5));
        Observer.Observe('u000C', Helper.Cell(1, 12, 5));
        Observer.Observe('u001F', Helper.Cell(1, 31, 5));
        Observer.Observe('uFFFE', Helper.Cell(1, 65534, 5));
        Observer.Observe('uFFFF', Helper.Cell(1, 65535, 5));
        Observer.Observe('uD800', Helper.Cell(1, 55296, 5));
        Observer.Observe('uDC00', Helper.Cell(1, 56320, 5));
        Observer.Expect('u0001', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u0008', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u000B', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u000C', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u001F', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uFFFE', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uFFFF', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uD800', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uDC00', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_NodeText_Allowed()
    begin
        Observer.Observe('u0009', Helper.Cell(1, 9, 5));
        Observer.Observe('u000A', Helper.Cell(1, 10, 5));
        Observer.Observe('u000D', Helper.Cell(1, 13, 5));
        Observer.Observe('u007F', Helper.Cell(1, 127, 5));
        Observer.Observe('u0085', Helper.Cell(1, 133, 5));
        Observer.Observe('uD7FF', Helper.Cell(1, 55295, 5));
        Observer.Observe('uE000', Helper.Cell(1, 57344, 5));
        Observer.Observe('uFFFD', Helper.Cell(1, 65533, 5));
        Observer.Observe('pair', Helper.Cell(1, -1, 5));
        Observer.Expect('u0009', 'ok <a>x\u0009y</a>');
        Observer.Expect('u000A', 'ok <a>x\u000D\u000Ay</a>');
        Observer.Expect('u000D', 'ok <a>x\u000D\u000Ay</a>');
        Observer.Expect('u007F', 'ok <a>x\u007Fy</a>');
        Observer.Expect('u0085', 'ok <a>x\u0085y</a>');
        Observer.Expect('uD7FF', 'ok <a>x\uD7FFy</a>');
        Observer.Expect('uE000', 'ok <a>x\uE000y</a>');
        Observer.Expect('uFFFD', 'ok <a>x\uFFFDy</a>');
        Observer.Expect('pair', 'ok <a>x\uD83D\uDE00y</a>');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_NodeStream_Disallowed()
    begin
        Observer.Observe('u0001', Helper.Cell(1, 1, 6));
        Observer.Observe('u0008', Helper.Cell(1, 8, 6));
        Observer.Observe('u000B', Helper.Cell(1, 11, 6));
        Observer.Observe('u000C', Helper.Cell(1, 12, 6));
        Observer.Observe('u001F', Helper.Cell(1, 31, 6));
        Observer.Observe('uFFFE', Helper.Cell(1, 65534, 6));
        Observer.Observe('uFFFF', Helper.Cell(1, 65535, 6));
        Observer.Observe('uD800', Helper.Cell(1, 55296, 6));
        Observer.Observe('uDC00', Helper.Cell(1, 56320, 6));
        Observer.Expect('u0001', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('u0008', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('u000B', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('u000C', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('u001F', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('uFFFE', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('uFFFF', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('uD800', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Expect('uDC00', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<a>');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_NodeStream_Allowed()
    begin
        Observer.Observe('u0009', Helper.Cell(1, 9, 6));
        Observer.Observe('u000A', Helper.Cell(1, 10, 6));
        Observer.Observe('u000D', Helper.Cell(1, 13, 6));
        Observer.Observe('u007F', Helper.Cell(1, 127, 6));
        Observer.Observe('u0085', Helper.Cell(1, 133, 6));
        Observer.Observe('uD7FF', Helper.Cell(1, 55295, 6));
        Observer.Observe('uE000', Helper.Cell(1, 57344, 6));
        Observer.Observe('uFFFD', Helper.Cell(1, 65533, 6));
        Observer.Observe('pair', Helper.Cell(1, -1, 6));
        Observer.Expect('u0009', 'ok \xEF\xBB\xBF<a>x\x09y</a>');
        Observer.Expect('u000A', 'ok \xEF\xBB\xBF<a>x\x0D\x0Ay</a>');
        Observer.Expect('u000D', 'ok \xEF\xBB\xBF<a>x\x0D\x0Ay</a>');
        Observer.Expect('u007F', 'ok \xEF\xBB\xBF<a>x\x7Fy</a>');
        Observer.Expect('u0085', 'ok \xEF\xBB\xBF<a>x\xC2\x85y</a>');
        Observer.Expect('uD7FF', 'ok \xEF\xBB\xBF<a>x\xED\x9F\xBFy</a>');
        Observer.Expect('uE000', 'ok \xEF\xBB\xBF<a>x\xEE\x80\x80y</a>');
        Observer.Expect('uFFFD', 'ok \xEF\xBB\xBF<a>x\xEF\xBF\xBDy</a>');
        Observer.Expect('pair', 'ok \xEF\xBB\xBF<a>x\xF0\x9F\x98\x80y</a>');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_DocOptText_Disallowed()
    begin
        Observer.Observe('u0001', Helper.Cell(1, 1, 7));
        Observer.Observe('u0008', Helper.Cell(1, 8, 7));
        Observer.Observe('u000B', Helper.Cell(1, 11, 7));
        Observer.Observe('u000C', Helper.Cell(1, 12, 7));
        Observer.Observe('u001F', Helper.Cell(1, 31, 7));
        Observer.Observe('uFFFE', Helper.Cell(1, 65534, 7));
        Observer.Observe('uFFFF', Helper.Cell(1, 65535, 7));
        Observer.Observe('uD800', Helper.Cell(1, 55296, 7));
        Observer.Observe('uDC00', Helper.Cell(1, 56320, 7));
        Observer.Expect('u0001', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u0008', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u000B', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u000C', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u001F', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uFFFE', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uFFFF', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uD800', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uDC00', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_DocOptText_Allowed()
    begin
        Observer.Observe('u0009', Helper.Cell(1, 9, 7));
        Observer.Observe('u000A', Helper.Cell(1, 10, 7));
        Observer.Observe('u000D', Helper.Cell(1, 13, 7));
        Observer.Observe('u007F', Helper.Cell(1, 127, 7));
        Observer.Observe('u0085', Helper.Cell(1, 133, 7));
        Observer.Observe('uD7FF', Helper.Cell(1, 55295, 7));
        Observer.Observe('uE000', Helper.Cell(1, 57344, 7));
        Observer.Observe('uFFFD', Helper.Cell(1, 65533, 7));
        Observer.Observe('pair', Helper.Cell(1, -1, 7));
        Observer.Expect('u0009', 'ok <?xml version="1.0" encoding="utf-16"?><a>x\u0009y</a>');
        Observer.Expect('u000A', 'ok <?xml version="1.0" encoding="utf-16"?><a>x\u000D\u000Ay</a>');
        Observer.Expect('u000D', 'ok <?xml version="1.0" encoding="utf-16"?><a>x\u000D\u000Ay</a>');
        Observer.Expect('u007F', 'ok <?xml version="1.0" encoding="utf-16"?><a>x\u007Fy</a>');
        Observer.Expect('u0085', 'ok <?xml version="1.0" encoding="utf-16"?><a>x\u0085y</a>');
        Observer.Expect('uD7FF', 'ok <?xml version="1.0" encoding="utf-16"?><a>x\uD7FFy</a>');
        Observer.Expect('uE000', 'ok <?xml version="1.0" encoding="utf-16"?><a>x\uE000y</a>');
        Observer.Expect('uFFFD', 'ok <?xml version="1.0" encoding="utf-16"?><a>x\uFFFDy</a>');
        Observer.Expect('pair', 'ok <?xml version="1.0" encoding="utf-16"?><a>x\uD83D\uDE00y</a>');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_DocOptStream_Disallowed()
    begin
        Observer.Observe('u0001', Helper.Cell(1, 1, 8));
        Observer.Observe('u0008', Helper.Cell(1, 8, 8));
        Observer.Observe('u000B', Helper.Cell(1, 11, 8));
        Observer.Observe('u000C', Helper.Cell(1, 12, 8));
        Observer.Observe('u001F', Helper.Cell(1, 31, 8));
        Observer.Observe('uFFFE', Helper.Cell(1, 65534, 8));
        Observer.Observe('uFFFF', Helper.Cell(1, 65535, 8));
        Observer.Observe('uD800', Helper.Cell(1, 55296, 8));
        Observer.Observe('uDC00', Helper.Cell(1, 56320, 8));
        Observer.Expect('u0001', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('u0008', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('u000B', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('u000C', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('u001F', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('uFFFE', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('uFFFF', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('uD800', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Expect('uDC00', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=\xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_DocOptStream_Allowed()
    begin
        Observer.Observe('u0009', Helper.Cell(1, 9, 8));
        Observer.Observe('u000A', Helper.Cell(1, 10, 8));
        Observer.Observe('u000D', Helper.Cell(1, 13, 8));
        Observer.Observe('u007F', Helper.Cell(1, 127, 8));
        Observer.Observe('u0085', Helper.Cell(1, 133, 8));
        Observer.Observe('uD7FF', Helper.Cell(1, 55295, 8));
        Observer.Observe('uE000', Helper.Cell(1, 57344, 8));
        Observer.Observe('uFFFD', Helper.Cell(1, 65533, 8));
        Observer.Observe('pair', Helper.Cell(1, -1, 8));
        Observer.Expect('u0009', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>x\x09y</a>');
        Observer.Expect('u000A', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>x\x0D\x0Ay</a>');
        Observer.Expect('u000D', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>x\x0D\x0Ay</a>');
        Observer.Expect('u007F', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>x\x7Fy</a>');
        Observer.Expect('u0085', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>x\xC2\x85y</a>');
        Observer.Expect('uD7FF', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>x\xED\x9F\xBFy</a>');
        Observer.Expect('uE000', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>x\xEE\x80\x80y</a>');
        Observer.Expect('uFFFD', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>x\xEF\xBF\xBDy</a>');
        Observer.Expect('pair', 'ok \xEF\xBB\xBF<?xml version="1.0" encoding="utf-8"?><a>x\xF0\x9F\x98\x80y</a>');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_ChildNodes_Disallowed()
    begin
        Observer.Observe('u0001', Helper.Cell(1, 1, 9));
        Observer.Observe('u0008', Helper.Cell(1, 8, 9));
        Observer.Observe('u000B', Helper.Cell(1, 11, 9));
        Observer.Observe('u000C', Helper.Cell(1, 12, 9));
        Observer.Observe('u001F', Helper.Cell(1, 31, 9));
        Observer.Observe('uFFFE', Helper.Cell(1, 65534, 9));
        Observer.Observe('uFFFF', Helper.Cell(1, 65535, 9));
        Observer.Observe('uD800', Helper.Cell(1, 55296, 9));
        Observer.Observe('uDC00', Helper.Cell(1, 56320, 9));
        Observer.Expect('u0001', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u0008', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u000B', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u000C', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u001F', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uFFFE', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uFFFF', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uD800', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uDC00', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_ChildNodes_Allowed()
    begin
        Observer.Observe('u0009', Helper.Cell(1, 9, 9));
        Observer.Observe('u000A', Helper.Cell(1, 10, 9));
        Observer.Observe('u000D', Helper.Cell(1, 13, 9));
        Observer.Observe('u007F', Helper.Cell(1, 127, 9));
        Observer.Observe('u0085', Helper.Cell(1, 133, 9));
        Observer.Observe('uD7FF', Helper.Cell(1, 55295, 9));
        Observer.Observe('uE000', Helper.Cell(1, 57344, 9));
        Observer.Observe('uFFFD', Helper.Cell(1, 65533, 9));
        Observer.Observe('pair', Helper.Cell(1, -1, 9));
        Observer.Expect('u0009', 'ok <a>x\u0009y</a>|');
        Observer.Expect('u000A', 'ok <a>x\u000D\u000Ay</a>|');
        Observer.Expect('u000D', 'ok <a>x\u000D\u000Ay</a>|');
        Observer.Expect('u007F', 'ok <a>x\u007Fy</a>|');
        Observer.Expect('u0085', 'ok <a>x\u0085y</a>|');
        Observer.Expect('uD7FF', 'ok <a>x\uD7FFy</a>|');
        Observer.Expect('uE000', 'ok <a>x\uE000y</a>|');
        Observer.Expect('uFFFD', 'ok <a>x\uFFFDy</a>|');
        Observer.Expect('pair', 'ok <a>x\uD83D\uDE00y</a>|');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_InnerXml_Disallowed()
    begin
        Observer.Observe('u0001', Helper.Cell(1, 1, 10));
        Observer.Observe('u0008', Helper.Cell(1, 8, 10));
        Observer.Observe('u000B', Helper.Cell(1, 11, 10));
        Observer.Observe('u000C', Helper.Cell(1, 12, 10));
        Observer.Observe('u001F', Helper.Cell(1, 31, 10));
        Observer.Observe('uFFFE', Helper.Cell(1, 65534, 10));
        Observer.Observe('uFFFF', Helper.Cell(1, 65535, 10));
        Observer.Expect('u0001', 'ok x&#x1;y');
        Observer.Expect('u0008', 'ok x&#x8;y');
        Observer.Expect('u000B', 'ok x&#xB;y');
        Observer.Expect('u000C', 'ok x&#xC;y');
        Observer.Expect('u001F', 'ok x&#x1F;y');
        Observer.Expect('uFFFE', 'ok x&#xFFFE;y');
        Observer.Expect('uFFFF', 'ok x&#xFFFF;y');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_InnerXml_Allowed()
    begin
        Observer.Observe('u0009', Helper.Cell(1, 9, 10));
        Observer.Observe('u000A', Helper.Cell(1, 10, 10));
        Observer.Observe('u000D', Helper.Cell(1, 13, 10));
        Observer.Observe('u007F', Helper.Cell(1, 127, 10));
        Observer.Observe('u0085', Helper.Cell(1, 133, 10));
        Observer.Observe('uD7FF', Helper.Cell(1, 55295, 10));
        Observer.Observe('uE000', Helper.Cell(1, 57344, 10));
        Observer.Observe('uFFFD', Helper.Cell(1, 65533, 10));
        Observer.Observe('pair', Helper.Cell(1, -1, 10));
        Observer.Expect('u0009', 'ok x\u0009y');
        Observer.Expect('u000A', 'ok x\u000Ay');
        Observer.Expect('u000D', 'ok x\u000Dy');
        Observer.Expect('u007F', 'ok x\u007Fy');
        Observer.Expect('u0085', 'ok x\u0085y');
        Observer.Expect('uD7FF', 'ok x\uD7FFy');
        Observer.Expect('uE000', 'ok x\uE000y');
        Observer.Expect('uFFFD', 'ok x\uFFFDy');
        Observer.Expect('pair', 'ok x\uD83D\uDE00y');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_TypedText_Disallowed()
    begin
        Observer.Observe('u0001', Helper.Cell(1, 1, 11));
        Observer.Observe('u0008', Helper.Cell(1, 8, 11));
        Observer.Observe('u000B', Helper.Cell(1, 11, 11));
        Observer.Observe('u000C', Helper.Cell(1, 12, 11));
        Observer.Observe('u001F', Helper.Cell(1, 31, 11));
        Observer.Observe('uFFFE', Helper.Cell(1, 65534, 11));
        Observer.Observe('uFFFF', Helper.Cell(1, 65535, 11));
        Observer.Observe('uD800', Helper.Cell(1, 55296, 11));
        Observer.Observe('uDC00', Helper.Cell(1, 56320, 11));
        Observer.Expect('u0001', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u0008', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u000B', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u000C', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('u001F', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uFFFE', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uFFFF', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uD800', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Expect('uDC00', 'write code=Argument text=Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown. result= stream=');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_TypedText_Allowed()
    begin
        Observer.Observe('u0009', Helper.Cell(1, 9, 11));
        Observer.Observe('u000A', Helper.Cell(1, 10, 11));
        Observer.Observe('u000D', Helper.Cell(1, 13, 11));
        Observer.Observe('u007F', Helper.Cell(1, 127, 11));
        Observer.Observe('u0085', Helper.Cell(1, 133, 11));
        Observer.Observe('uD7FF', Helper.Cell(1, 55295, 11));
        Observer.Observe('uE000', Helper.Cell(1, 57344, 11));
        Observer.Observe('uFFFD', Helper.Cell(1, 65533, 11));
        Observer.Observe('pair', Helper.Cell(1, -1, 11));
        Observer.Expect('u0009', 'ok <a>x\u0009y</a>');
        Observer.Expect('u000A', 'ok <a>x\u000D\u000Ay</a>');
        Observer.Expect('u000D', 'ok <a>x\u000D\u000Ay</a>');
        Observer.Expect('u007F', 'ok <a>x\u007Fy</a>');
        Observer.Expect('u0085', 'ok <a>x\u0085y</a>');
        Observer.Expect('uD7FF', 'ok <a>x\uD7FFy</a>');
        Observer.Expect('uE000', 'ok <a>x\uE000y</a>');
        Observer.Expect('uFFFD', 'ok <a>x\uFFFDy</a>');
        Observer.Expect('pair', 'ok <a>x\uD83D\uDE00y</a>');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryInnerXml(Shape: Text; Value: Text; var Result: Text)
    var
        Root: XmlElement;
        Child: XmlElement;
        GrandChild: XmlElement;
    begin
        Root := XmlElement.Create('a');
        case Shape of
            'text then element':
                begin
                    Root.Add(XmlText.Create(Value));
                    Root.Add(XmlElement.Create('e'));
                end;
            'element then text':
                begin
                    Root.Add(XmlElement.Create('e'));
                    Root.Add(XmlText.Create(Value));
                end;
            'text element text':
                begin
                    Root.Add(XmlText.Create(Value));
                    Root.Add(XmlElement.Create('e'));
                    Root.Add(XmlText.Create(Value));
                end;
            'clean text, element, text':
                begin
                    Root.Add(XmlText.Create('t'));
                    Root.Add(XmlElement.Create('e'));
                    Root.Add(XmlText.Create(Value));
                end;
            'text then comment':
                begin
                    Root.Add(XmlText.Create(Value));
                    Root.Add(XmlComment.Create('c'));
                end;
            'comment then text':
                begin
                    Root.Add(XmlComment.Create('c'));
                    Root.Add(XmlText.Create(Value));
                end;
            'text then CDATA':
                begin
                    Root.Add(XmlText.Create(Value));
                    Root.Add(XmlCData.Create('d'));
                end;
            'CDATA then text':
                begin
                    Root.Add(XmlCData.Create('d'));
                    Root.Add(XmlText.Create(Value));
                end;
            'text then PI':
                begin
                    Root.Add(XmlText.Create(Value));
                    Root.Add(XmlProcessingInstruction.Create('t', 'p'));
                end;
            'PI then text':
                begin
                    Root.Add(XmlProcessingInstruction.Create('t', 'p'));
                    Root.Add(XmlText.Create(Value));
                end;
            'text then text':
                begin
                    Root.Add(XmlText.Create(Value));
                    Root.Add(XmlText.Create(Value));
                end;
            'comment then element':
                begin
                    Root.Add(XmlComment.Create(Value));
                    Root.Add(XmlElement.Create('e'));
                end;
            'CDATA then element':
                begin
                    Root.Add(XmlCData.Create(Value));
                    Root.Add(XmlElement.Create('e'));
                end;
            'PI then element':
                begin
                    Root.Add(XmlProcessingInstruction.Create('t', Value));
                    Root.Add(XmlElement.Create('e'));
                end;
            'text then comment with it':
                begin
                    Root.Add(XmlText.Create('t'));
                    Root.Add(XmlComment.Create(Value));
                end;
            'text then CDATA with it':
                begin
                    Root.Add(XmlText.Create('t'));
                    Root.Add(XmlCData.Create(Value));
                end;
            'text then PI with it':
                begin
                    Root.Add(XmlText.Create('t'));
                    Root.Add(XmlProcessingInstruction.Create('t', Value));
                end;
            'child text':
                begin
                    Root.Add(XmlElement.Create('b', '', Value));
                end;
            'child text then text':
                begin
                    Root.Add(XmlElement.Create('b', '', Value));
                    Root.Add(XmlText.Create('t'));
                end;
            'text then child text':
                begin
                    Root.Add(XmlText.Create('t'));
                    Root.Add(XmlElement.Create('b', '', Value));
                end;
            'two child texts':
                begin
                    Root.Add(XmlElement.Create('b', '', Value));
                    Root.Add(XmlElement.Create('b', '', Value));
                end;
            'grandchild text':
                begin
                    Child := XmlElement.Create('b');
                    Child.Add(XmlElement.Create('c', '', Value));
                    Root.Add(Child);
                end;
            'child in namespace text':
                begin
                    Root.Add(XmlElement.Create('b', 'urn:n', Value));
                end;
            'child comment':
                begin
                    Child := XmlElement.Create('b');
                    Child.Add(XmlComment.Create(Value));
                    Root.Add(Child);
                end;
            'child CDATA':
                begin
                    Child := XmlElement.Create('b');
                    Child.Add(XmlCData.Create(Value));
                    Root.Add(Child);
                end;
            'child PI':
                begin
                    Child := XmlElement.Create('b');
                    Child.Add(XmlProcessingInstruction.Create('t', Value));
                    Root.Add(Child);
                end;
            'child attribute':
                begin
                    Child := XmlElement.Create('b');
                    Child.SetAttribute('k', Value);
                    Root.Add(Child);
                end;
            'grandchild attribute':
                begin
                    Child := XmlElement.Create('b');
                    GrandChild := XmlElement.Create('c');
                    GrandChild.SetAttribute('k', Value);
                    Child.Add(GrandChild);
                    Root.Add(Child);
                end;
            'text then child attribute':
                begin
                    Root.Add(XmlText.Create('t'));
                    Child := XmlElement.Create('b');
                    Child.SetAttribute('k', Value);
                    Root.Add(Child);
                end;
            'element then child attribute':
                begin
                    Root.Add(XmlElement.Create('e'));
                    Child := XmlElement.Create('b');
                    Child.SetAttribute('k', Value);
                    Root.Add(Child);
                end;
            'child attribute then text':
                begin
                    Child := XmlElement.Create('b');
                    Child.SetAttribute('k', Value);
                    Root.Add(Child);
                    Root.Add(XmlText.Create('t'));
                end;
            'child in namespace attribute':
                begin
                    Child := XmlElement.Create('b', 'urn:n');
                    Child.SetAttribute('k', Value);
                    Root.Add(Child);
                end;
            'grandchild without namespace attribute':
                begin
                    Child := XmlElement.Create('b', 'urn:n');
                    GrandChild := XmlElement.Create('c');
                    GrandChild.SetAttribute('k', Value);
                    Child.Add(GrandChild);
                    Root.Add(Child);
                end;
            'comment then child attribute':
                begin
                    Root.Add(XmlComment.Create('c'));
                    Child := XmlElement.Create('b');
                    Child.SetAttribute('k', Value);
                    Root.Add(Child);
                end;
            'child attribute then comment':
                begin
                    Child := XmlElement.Create('b');
                    Child.SetAttribute('k', Value);
                    Root.Add(Child);
                    Root.Add(XmlComment.Create('c'));
                end;
            'CDATA then child attribute':
                begin
                    Root.Add(XmlCData.Create('d'));
                    Child := XmlElement.Create('b');
                    Child.SetAttribute('k', Value);
                    Root.Add(Child);
                end;
            'child attribute then CDATA':
                begin
                    Child := XmlElement.Create('b');
                    Child.SetAttribute('k', Value);
                    Root.Add(Child);
                    Root.Add(XmlCData.Create('d'));
                end;
            'PI then child attribute':
                begin
                    Root.Add(XmlProcessingInstruction.Create('t', 'p'));
                    Child := XmlElement.Create('b');
                    Child.SetAttribute('k', Value);
                    Root.Add(Child);
                end;
            'child attribute then PI':
                begin
                    Child := XmlElement.Create('b');
                    Child.SetAttribute('k', Value);
                    Root.Add(Child);
                    Root.Add(XmlProcessingInstruction.Create('t', 'p'));
                end;
            'child attribute then element':
                begin
                    Child := XmlElement.Create('b');
                    Child.SetAttribute('k', Value);
                    Root.Add(Child);
                    Root.Add(XmlElement.Create('e'));
                end;
            'two child attributes':
                begin
                    Child := XmlElement.Create('b');
                    Child.SetAttribute('k', Value);
                    Root.Add(Child);
                    Child := XmlElement.Create('b');
                    Child.SetAttribute('k', Value);
                    Root.Add(Child);
                end;
            'two attributes of a child':
                begin
                    Child := XmlElement.Create('b');
                    Child.SetAttribute('k', Value);
                    Child.SetAttribute('m', Value);
                    Root.Add(Child);
                end;
            'child attribute and text':
                begin
                    Child := XmlElement.Create('b');
                    Child.SetAttribute('k', Value);
                    Child.Add(XmlText.Create(Value));
                    Root.Add(Child);
                end;
            else
                Error('unknown shape %1', Shape);
        end;
        Result := Root.InnerXml();
    end;

    // InnerXml of <a> whose content has the shape, with x<character>y at the marked place.
    local procedure ShapeInnerXml(Shape: Text; Code: Integer): Text
    var
        Result: Text;
    begin
        ClearLastError();
        if TryInnerXml(Shape, 'x' + Helper.Ch(Code) + 'y', Result) then
            exit('ok ' + Helper.Esc(Result));
        exit('error code=' + GetLastErrorCode() + ' text=' + Helper.Esc(GetLastErrorText()));
    end;

    local procedure Initialize()
    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
    begin
        FixtureCleanup.Initialize();
    end;

    [Test]
    procedure XmlElement_InnerXml_TextBesideElement_WritesForbiddenCharAsReference()
    begin
        Initialize();

        Observer.Observe('text then element u0001', ShapeInnerXml('text then element', 1));
        Observer.Observe('text then element u001F', ShapeInnerXml('text then element', 31));
        Observer.Observe('text then element uFFFE', ShapeInnerXml('text then element', 65534));
        Observer.Observe('element then text u0001', ShapeInnerXml('element then text', 1));
        Observer.Observe('element then text u001F', ShapeInnerXml('element then text', 31));
        Observer.Observe('element then text uFFFE', ShapeInnerXml('element then text', 65534));
        Observer.Observe('text element text u0001', ShapeInnerXml('text element text', 1));
        Observer.Observe('text element text u001F', ShapeInnerXml('text element text', 31));
        Observer.Observe('text element text uFFFE', ShapeInnerXml('text element text', 65534));
        Observer.Observe('clean text, element, text u0001', ShapeInnerXml('clean text, element, text', 1));
        Observer.Observe('clean text, element, text u001F', ShapeInnerXml('clean text, element, text', 31));
        Observer.Observe('clean text, element, text uFFFE', ShapeInnerXml('clean text, element, text', 65534));
        Observer.Expect('text then element u0001', 'ok x&#x1;y<e />');
        Observer.Expect('text then element u001F', 'ok x&#x1F;y<e />');
        Observer.Expect('text then element uFFFE', 'ok x&#xFFFE;y<e />');
        Observer.Expect('element then text u0001', 'ok <e />x&#x1;y');
        Observer.Expect('element then text u001F', 'ok <e />x&#x1F;y');
        Observer.Expect('element then text uFFFE', 'ok <e />x&#xFFFE;y');
        Observer.Expect('text element text u0001', 'ok x&#x1;y<e />x&#x1;y');
        Observer.Expect('text element text u001F', 'ok x&#x1F;y<e />x&#x1F;y');
        Observer.Expect('text element text uFFFE', 'ok x&#xFFFE;y<e />x&#xFFFE;y');
        Observer.Expect('clean text, element, text u0001', 'ok t<e />x&#x1;y');
        Observer.Expect('clean text, element, text u001F', 'ok t<e />x&#x1F;y');
        Observer.Expect('clean text, element, text uFFFE', 'ok t<e />x&#xFFFE;y');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_InnerXml_TextBesideElement_KeepsTabAndLineEnds()
    begin
        Initialize();

        Observer.Observe('text then element u0009', ShapeInnerXml('text then element', 9));
        Observer.Observe('text then element u000A', ShapeInnerXml('text then element', 10));
        Observer.Observe('text then element u000D', ShapeInnerXml('text then element', 13));
        Observer.Observe('element then text u0009', ShapeInnerXml('element then text', 9));
        Observer.Observe('element then text u000A', ShapeInnerXml('element then text', 10));
        Observer.Observe('element then text u000D', ShapeInnerXml('element then text', 13));
        Observer.Observe('text element text u0009', ShapeInnerXml('text element text', 9));
        Observer.Observe('text element text u000A', ShapeInnerXml('text element text', 10));
        Observer.Observe('text element text u000D', ShapeInnerXml('text element text', 13));
        Observer.Observe('clean text, element, text u0009', ShapeInnerXml('clean text, element, text', 9));
        Observer.Observe('clean text, element, text u000A', ShapeInnerXml('clean text, element, text', 10));
        Observer.Observe('clean text, element, text u000D', ShapeInnerXml('clean text, element, text', 13));
        Observer.Expect('text then element u0009', 'ok x\u0009y<e />');
        Observer.Expect('text then element u000A', 'ok x\u000Ay<e />');
        Observer.Expect('text then element u000D', 'ok x\u000Dy<e />');
        Observer.Expect('element then text u0009', 'ok <e />x\u0009y');
        Observer.Expect('element then text u000A', 'ok <e />x\u000Ay');
        Observer.Expect('element then text u000D', 'ok <e />x\u000Dy');
        Observer.Expect('text element text u0009', 'ok x\u0009y<e />x\u0009y');
        Observer.Expect('text element text u000A', 'ok x\u000Ay<e />x\u000Ay');
        Observer.Expect('text element text u000D', 'ok x\u000Dy<e />x\u000Dy');
        Observer.Expect('clean text, element, text u0009', 'ok t<e />x\u0009y');
        Observer.Expect('clean text, element, text u000A', 'ok t<e />x\u000Ay');
        Observer.Expect('clean text, element, text u000D', 'ok t<e />x\u000Dy');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_InnerXml_TextBesideCommentCDataPI_WritesForbiddenCharAsReference()
    begin
        Initialize();

        Observer.Observe('text then comment u0001', ShapeInnerXml('text then comment', 1));
        Observer.Observe('text then comment u001F', ShapeInnerXml('text then comment', 31));
        Observer.Observe('text then comment uFFFE', ShapeInnerXml('text then comment', 65534));
        Observer.Observe('comment then text u0001', ShapeInnerXml('comment then text', 1));
        Observer.Observe('comment then text u001F', ShapeInnerXml('comment then text', 31));
        Observer.Observe('comment then text uFFFE', ShapeInnerXml('comment then text', 65534));
        Observer.Observe('text then CDATA u0001', ShapeInnerXml('text then CDATA', 1));
        Observer.Observe('text then CDATA u001F', ShapeInnerXml('text then CDATA', 31));
        Observer.Observe('text then CDATA uFFFE', ShapeInnerXml('text then CDATA', 65534));
        Observer.Observe('CDATA then text u0001', ShapeInnerXml('CDATA then text', 1));
        Observer.Observe('CDATA then text u001F', ShapeInnerXml('CDATA then text', 31));
        Observer.Observe('CDATA then text uFFFE', ShapeInnerXml('CDATA then text', 65534));
        Observer.Observe('text then PI u0001', ShapeInnerXml('text then PI', 1));
        Observer.Observe('text then PI u001F', ShapeInnerXml('text then PI', 31));
        Observer.Observe('text then PI uFFFE', ShapeInnerXml('text then PI', 65534));
        Observer.Observe('PI then text u0001', ShapeInnerXml('PI then text', 1));
        Observer.Observe('PI then text u001F', ShapeInnerXml('PI then text', 31));
        Observer.Observe('PI then text uFFFE', ShapeInnerXml('PI then text', 65534));
        Observer.Observe('text then text u0001', ShapeInnerXml('text then text', 1));
        Observer.Observe('text then text u001F', ShapeInnerXml('text then text', 31));
        Observer.Observe('text then text uFFFE', ShapeInnerXml('text then text', 65534));
        Observer.Expect('text then comment u0001', 'ok x&#x1;y<!--c-->');
        Observer.Expect('text then comment u001F', 'ok x&#x1F;y<!--c-->');
        Observer.Expect('text then comment uFFFE', 'ok x&#xFFFE;y<!--c-->');
        Observer.Expect('comment then text u0001', 'ok <!--c-->x&#x1;y');
        Observer.Expect('comment then text u001F', 'ok <!--c-->x&#x1F;y');
        Observer.Expect('comment then text uFFFE', 'ok <!--c-->x&#xFFFE;y');
        Observer.Expect('text then CDATA u0001', 'ok x&#x1;y<![CDATA[d]]>');
        Observer.Expect('text then CDATA u001F', 'ok x&#x1F;y<![CDATA[d]]>');
        Observer.Expect('text then CDATA uFFFE', 'ok x&#xFFFE;y<![CDATA[d]]>');
        Observer.Expect('CDATA then text u0001', 'ok <![CDATA[d]]>x&#x1;y');
        Observer.Expect('CDATA then text u001F', 'ok <![CDATA[d]]>x&#x1F;y');
        Observer.Expect('CDATA then text uFFFE', 'ok <![CDATA[d]]>x&#xFFFE;y');
        Observer.Expect('text then PI u0001', 'ok x&#x1;y<?t p?>');
        Observer.Expect('text then PI u001F', 'ok x&#x1F;y<?t p?>');
        Observer.Expect('text then PI uFFFE', 'ok x&#xFFFE;y<?t p?>');
        Observer.Expect('PI then text u0001', 'ok <?t p?>x&#x1;y');
        Observer.Expect('PI then text u001F', 'ok <?t p?>x&#x1F;y');
        Observer.Expect('PI then text uFFFE', 'ok <?t p?>x&#xFFFE;y');
        Observer.Expect('text then text u0001', 'ok x&#x1;yx&#x1;y');
        Observer.Expect('text then text u001F', 'ok x&#x1F;yx&#x1F;y');
        Observer.Expect('text then text uFFFE', 'ok x&#xFFFE;yx&#xFFFE;y');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_InnerXml_TextBesideCommentCDataPI_KeepsTabAndLineEnds()
    begin
        Initialize();

        Observer.Observe('text then comment u0009', ShapeInnerXml('text then comment', 9));
        Observer.Observe('text then comment u000A', ShapeInnerXml('text then comment', 10));
        Observer.Observe('text then comment u000D', ShapeInnerXml('text then comment', 13));
        Observer.Observe('comment then text u0009', ShapeInnerXml('comment then text', 9));
        Observer.Observe('comment then text u000A', ShapeInnerXml('comment then text', 10));
        Observer.Observe('comment then text u000D', ShapeInnerXml('comment then text', 13));
        Observer.Observe('text then CDATA u0009', ShapeInnerXml('text then CDATA', 9));
        Observer.Observe('text then CDATA u000A', ShapeInnerXml('text then CDATA', 10));
        Observer.Observe('text then CDATA u000D', ShapeInnerXml('text then CDATA', 13));
        Observer.Observe('CDATA then text u0009', ShapeInnerXml('CDATA then text', 9));
        Observer.Observe('CDATA then text u000A', ShapeInnerXml('CDATA then text', 10));
        Observer.Observe('CDATA then text u000D', ShapeInnerXml('CDATA then text', 13));
        Observer.Observe('text then PI u0009', ShapeInnerXml('text then PI', 9));
        Observer.Observe('text then PI u000A', ShapeInnerXml('text then PI', 10));
        Observer.Observe('text then PI u000D', ShapeInnerXml('text then PI', 13));
        Observer.Observe('PI then text u0009', ShapeInnerXml('PI then text', 9));
        Observer.Observe('PI then text u000A', ShapeInnerXml('PI then text', 10));
        Observer.Observe('PI then text u000D', ShapeInnerXml('PI then text', 13));
        Observer.Observe('text then text u0009', ShapeInnerXml('text then text', 9));
        Observer.Observe('text then text u000A', ShapeInnerXml('text then text', 10));
        Observer.Observe('text then text u000D', ShapeInnerXml('text then text', 13));
        Observer.Expect('text then comment u0009', 'ok x\u0009y<!--c-->');
        Observer.Expect('text then comment u000A', 'ok x\u000Ay<!--c-->');
        Observer.Expect('text then comment u000D', 'ok x\u000Dy<!--c-->');
        Observer.Expect('comment then text u0009', 'ok <!--c-->x\u0009y');
        Observer.Expect('comment then text u000A', 'ok <!--c-->x\u000Ay');
        Observer.Expect('comment then text u000D', 'ok <!--c-->x\u000Dy');
        Observer.Expect('text then CDATA u0009', 'ok x\u0009y<![CDATA[d]]>');
        Observer.Expect('text then CDATA u000A', 'ok x\u000Ay<![CDATA[d]]>');
        Observer.Expect('text then CDATA u000D', 'ok x\u000Dy<![CDATA[d]]>');
        Observer.Expect('CDATA then text u0009', 'ok <![CDATA[d]]>x\u0009y');
        Observer.Expect('CDATA then text u000A', 'ok <![CDATA[d]]>x\u000Ay');
        Observer.Expect('CDATA then text u000D', 'ok <![CDATA[d]]>x\u000Dy');
        Observer.Expect('text then PI u0009', 'ok x\u0009y<?t p?>');
        Observer.Expect('text then PI u000A', 'ok x\u000Ay<?t p?>');
        Observer.Expect('text then PI u000D', 'ok x\u000Dy<?t p?>');
        Observer.Expect('PI then text u0009', 'ok <?t p?>x\u0009y');
        Observer.Expect('PI then text u000A', 'ok <?t p?>x\u000Ay');
        Observer.Expect('PI then text u000D', 'ok <?t p?>x\u000Dy');
        Observer.Expect('text then text u0009', 'ok x\u0009yx\u0009y');
        Observer.Expect('text then text u000A', 'ok x\u000Ayx\u000Ay');
        Observer.Expect('text then text u000D', 'ok x\u000Dyx\u000Dy');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_InnerXml_MarkupBesideOthers_KeepsForbiddenCharRaw()
    begin
        Initialize();

        Observer.Observe('comment then element u0001', ShapeInnerXml('comment then element', 1));
        Observer.Observe('comment then element u001F', ShapeInnerXml('comment then element', 31));
        Observer.Observe('comment then element uFFFE', ShapeInnerXml('comment then element', 65534));
        Observer.Observe('CDATA then element u0001', ShapeInnerXml('CDATA then element', 1));
        Observer.Observe('CDATA then element u001F', ShapeInnerXml('CDATA then element', 31));
        Observer.Observe('CDATA then element uFFFE', ShapeInnerXml('CDATA then element', 65534));
        Observer.Observe('PI then element u0001', ShapeInnerXml('PI then element', 1));
        Observer.Observe('PI then element u001F', ShapeInnerXml('PI then element', 31));
        Observer.Observe('PI then element uFFFE', ShapeInnerXml('PI then element', 65534));
        Observer.Observe('text then comment with it u0001', ShapeInnerXml('text then comment with it', 1));
        Observer.Observe('text then comment with it u001F', ShapeInnerXml('text then comment with it', 31));
        Observer.Observe('text then comment with it uFFFE', ShapeInnerXml('text then comment with it', 65534));
        Observer.Observe('text then CDATA with it u0001', ShapeInnerXml('text then CDATA with it', 1));
        Observer.Observe('text then CDATA with it u001F', ShapeInnerXml('text then CDATA with it', 31));
        Observer.Observe('text then CDATA with it uFFFE', ShapeInnerXml('text then CDATA with it', 65534));
        Observer.Observe('text then PI with it u0001', ShapeInnerXml('text then PI with it', 1));
        Observer.Observe('text then PI with it u001F', ShapeInnerXml('text then PI with it', 31));
        Observer.Observe('text then PI with it uFFFE', ShapeInnerXml('text then PI with it', 65534));
        Observer.Expect('comment then element u0001', 'ok <!--x\u0001y--><e />');
        Observer.Expect('comment then element u001F', 'ok <!--x\u001Fy--><e />');
        Observer.Expect('comment then element uFFFE', 'ok <!--x\uFFFEy--><e />');
        Observer.Expect('CDATA then element u0001', 'ok <![CDATA[x\u0001y]]><e />');
        Observer.Expect('CDATA then element u001F', 'ok <![CDATA[x\u001Fy]]><e />');
        Observer.Expect('CDATA then element uFFFE', 'ok <![CDATA[x\uFFFEy]]><e />');
        Observer.Expect('PI then element u0001', 'ok <?t x\u0001y?><e />');
        Observer.Expect('PI then element u001F', 'ok <?t x\u001Fy?><e />');
        Observer.Expect('PI then element uFFFE', 'ok <?t x\uFFFEy?><e />');
        Observer.Expect('text then comment with it u0001', 'ok t<!--x\u0001y-->');
        Observer.Expect('text then comment with it u001F', 'ok t<!--x\u001Fy-->');
        Observer.Expect('text then comment with it uFFFE', 'ok t<!--x\uFFFEy-->');
        Observer.Expect('text then CDATA with it u0001', 'ok t<![CDATA[x\u0001y]]>');
        Observer.Expect('text then CDATA with it u001F', 'ok t<![CDATA[x\u001Fy]]>');
        Observer.Expect('text then CDATA with it uFFFE', 'ok t<![CDATA[x\uFFFEy]]>');
        Observer.Expect('text then PI with it u0001', 'ok t<?t x\u0001y?>');
        Observer.Expect('text then PI with it u001F', 'ok t<?t x\u001Fy?>');
        Observer.Expect('text then PI with it uFFFE', 'ok t<?t x\uFFFEy?>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_InnerXml_MarkupBesideOthers_KeepsTabAndLineEnds()
    begin
        Initialize();

        Observer.Observe('comment then element u0009', ShapeInnerXml('comment then element', 9));
        Observer.Observe('comment then element u000A', ShapeInnerXml('comment then element', 10));
        Observer.Observe('comment then element u000D', ShapeInnerXml('comment then element', 13));
        Observer.Observe('CDATA then element u0009', ShapeInnerXml('CDATA then element', 9));
        Observer.Observe('CDATA then element u000A', ShapeInnerXml('CDATA then element', 10));
        Observer.Observe('CDATA then element u000D', ShapeInnerXml('CDATA then element', 13));
        Observer.Observe('PI then element u0009', ShapeInnerXml('PI then element', 9));
        Observer.Observe('PI then element u000A', ShapeInnerXml('PI then element', 10));
        Observer.Observe('PI then element u000D', ShapeInnerXml('PI then element', 13));
        Observer.Observe('text then comment with it u0009', ShapeInnerXml('text then comment with it', 9));
        Observer.Observe('text then comment with it u000A', ShapeInnerXml('text then comment with it', 10));
        Observer.Observe('text then comment with it u000D', ShapeInnerXml('text then comment with it', 13));
        Observer.Observe('text then CDATA with it u0009', ShapeInnerXml('text then CDATA with it', 9));
        Observer.Observe('text then CDATA with it u000A', ShapeInnerXml('text then CDATA with it', 10));
        Observer.Observe('text then CDATA with it u000D', ShapeInnerXml('text then CDATA with it', 13));
        Observer.Observe('text then PI with it u0009', ShapeInnerXml('text then PI with it', 9));
        Observer.Observe('text then PI with it u000A', ShapeInnerXml('text then PI with it', 10));
        Observer.Observe('text then PI with it u000D', ShapeInnerXml('text then PI with it', 13));
        Observer.Expect('comment then element u0009', 'ok <!--x\u0009y--><e />');
        Observer.Expect('comment then element u000A', 'ok <!--x\u000Ay--><e />');
        Observer.Expect('comment then element u000D', 'ok <!--x\u000Dy--><e />');
        Observer.Expect('CDATA then element u0009', 'ok <![CDATA[x\u0009y]]><e />');
        Observer.Expect('CDATA then element u000A', 'ok <![CDATA[x\u000Ay]]><e />');
        Observer.Expect('CDATA then element u000D', 'ok <![CDATA[x\u000Dy]]><e />');
        Observer.Expect('PI then element u0009', 'ok <?t x\u0009y?><e />');
        Observer.Expect('PI then element u000A', 'ok <?t x\u000Ay?><e />');
        Observer.Expect('PI then element u000D', 'ok <?t x\u000Dy?><e />');
        Observer.Expect('text then comment with it u0009', 'ok t<!--x\u0009y-->');
        Observer.Expect('text then comment with it u000A', 'ok t<!--x\u000Ay-->');
        Observer.Expect('text then comment with it u000D', 'ok t<!--x\u000Dy-->');
        Observer.Expect('text then CDATA with it u0009', 'ok t<![CDATA[x\u0009y]]>');
        Observer.Expect('text then CDATA with it u000A', 'ok t<![CDATA[x\u000Ay]]>');
        Observer.Expect('text then CDATA with it u000D', 'ok t<![CDATA[x\u000Dy]]>');
        Observer.Expect('text then PI with it u0009', 'ok t<?t x\u0009y?>');
        Observer.Expect('text then PI with it u000A', 'ok t<?t x\u000Ay?>');
        Observer.Expect('text then PI with it u000D', 'ok t<?t x\u000Dy?>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_InnerXml_ChildElementText_WritesForbiddenCharAsReference()
    begin
        Initialize();

        Observer.Observe('child text u0001', ShapeInnerXml('child text', 1));
        Observer.Observe('child text u001F', ShapeInnerXml('child text', 31));
        Observer.Observe('child text uFFFE', ShapeInnerXml('child text', 65534));
        Observer.Observe('child text then text u0001', ShapeInnerXml('child text then text', 1));
        Observer.Observe('child text then text u001F', ShapeInnerXml('child text then text', 31));
        Observer.Observe('child text then text uFFFE', ShapeInnerXml('child text then text', 65534));
        Observer.Observe('text then child text u0001', ShapeInnerXml('text then child text', 1));
        Observer.Observe('text then child text u001F', ShapeInnerXml('text then child text', 31));
        Observer.Observe('text then child text uFFFE', ShapeInnerXml('text then child text', 65534));
        Observer.Observe('two child texts u0001', ShapeInnerXml('two child texts', 1));
        Observer.Observe('two child texts u001F', ShapeInnerXml('two child texts', 31));
        Observer.Observe('two child texts uFFFE', ShapeInnerXml('two child texts', 65534));
        Observer.Observe('grandchild text u0001', ShapeInnerXml('grandchild text', 1));
        Observer.Observe('grandchild text u001F', ShapeInnerXml('grandchild text', 31));
        Observer.Observe('grandchild text uFFFE', ShapeInnerXml('grandchild text', 65534));
        Observer.Observe('child in namespace text u0001', ShapeInnerXml('child in namespace text', 1));
        Observer.Observe('child in namespace text u001F', ShapeInnerXml('child in namespace text', 31));
        Observer.Observe('child in namespace text uFFFE', ShapeInnerXml('child in namespace text', 65534));
        Observer.Expect('child text u0001', 'ok <b>x&#x1;y</b>');
        Observer.Expect('child text u001F', 'ok <b>x&#x1F;y</b>');
        Observer.Expect('child text uFFFE', 'ok <b>x&#xFFFE;y</b>');
        Observer.Expect('child text then text u0001', 'ok <b>x&#x1;y</b>t');
        Observer.Expect('child text then text u001F', 'ok <b>x&#x1F;y</b>t');
        Observer.Expect('child text then text uFFFE', 'ok <b>x&#xFFFE;y</b>t');
        Observer.Expect('text then child text u0001', 'ok t<b>x&#x1;y</b>');
        Observer.Expect('text then child text u001F', 'ok t<b>x&#x1F;y</b>');
        Observer.Expect('text then child text uFFFE', 'ok t<b>x&#xFFFE;y</b>');
        Observer.Expect('two child texts u0001', 'ok <b>x&#x1;y</b><b>x&#x1;y</b>');
        Observer.Expect('two child texts u001F', 'ok <b>x&#x1F;y</b><b>x&#x1F;y</b>');
        Observer.Expect('two child texts uFFFE', 'ok <b>x&#xFFFE;y</b><b>x&#xFFFE;y</b>');
        Observer.Expect('grandchild text u0001', 'ok <b><c>x&#x1;y</c></b>');
        Observer.Expect('grandchild text u001F', 'ok <b><c>x&#x1F;y</c></b>');
        Observer.Expect('grandchild text uFFFE', 'ok <b><c>x&#xFFFE;y</c></b>');
        Observer.Expect('child in namespace text u0001', 'ok <b xmlns="urn:n">x&#x1;y</b>');
        Observer.Expect('child in namespace text u001F', 'ok <b xmlns="urn:n">x&#x1F;y</b>');
        Observer.Expect('child in namespace text uFFFE', 'ok <b xmlns="urn:n">x&#xFFFE;y</b>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_InnerXml_ChildElementText_KeepsTabAndLineEnds()
    begin
        Initialize();

        Observer.Observe('child text u0009', ShapeInnerXml('child text', 9));
        Observer.Observe('child text u000A', ShapeInnerXml('child text', 10));
        Observer.Observe('child text u000D', ShapeInnerXml('child text', 13));
        Observer.Observe('child text then text u0009', ShapeInnerXml('child text then text', 9));
        Observer.Observe('child text then text u000A', ShapeInnerXml('child text then text', 10));
        Observer.Observe('child text then text u000D', ShapeInnerXml('child text then text', 13));
        Observer.Observe('text then child text u0009', ShapeInnerXml('text then child text', 9));
        Observer.Observe('text then child text u000A', ShapeInnerXml('text then child text', 10));
        Observer.Observe('text then child text u000D', ShapeInnerXml('text then child text', 13));
        Observer.Observe('two child texts u0009', ShapeInnerXml('two child texts', 9));
        Observer.Observe('two child texts u000A', ShapeInnerXml('two child texts', 10));
        Observer.Observe('two child texts u000D', ShapeInnerXml('two child texts', 13));
        Observer.Observe('grandchild text u0009', ShapeInnerXml('grandchild text', 9));
        Observer.Observe('grandchild text u000A', ShapeInnerXml('grandchild text', 10));
        Observer.Observe('grandchild text u000D', ShapeInnerXml('grandchild text', 13));
        Observer.Observe('child in namespace text u0009', ShapeInnerXml('child in namespace text', 9));
        Observer.Observe('child in namespace text u000A', ShapeInnerXml('child in namespace text', 10));
        Observer.Observe('child in namespace text u000D', ShapeInnerXml('child in namespace text', 13));
        Observer.Expect('child text u0009', 'ok <b>x\u0009y</b>');
        Observer.Expect('child text u000A', 'ok <b>x\u000Ay</b>');
        Observer.Expect('child text u000D', 'ok <b>x\u000Dy</b>');
        Observer.Expect('child text then text u0009', 'ok <b>x\u0009y</b>t');
        Observer.Expect('child text then text u000A', 'ok <b>x\u000Ay</b>t');
        Observer.Expect('child text then text u000D', 'ok <b>x\u000Dy</b>t');
        Observer.Expect('text then child text u0009', 'ok t<b>x\u0009y</b>');
        Observer.Expect('text then child text u000A', 'ok t<b>x\u000Ay</b>');
        Observer.Expect('text then child text u000D', 'ok t<b>x\u000Dy</b>');
        Observer.Expect('two child texts u0009', 'ok <b>x\u0009y</b><b>x\u0009y</b>');
        Observer.Expect('two child texts u000A', 'ok <b>x\u000Ay</b><b>x\u000Ay</b>');
        Observer.Expect('two child texts u000D', 'ok <b>x\u000Dy</b><b>x\u000Dy</b>');
        Observer.Expect('grandchild text u0009', 'ok <b><c>x\u0009y</c></b>');
        Observer.Expect('grandchild text u000A', 'ok <b><c>x\u000Ay</c></b>');
        Observer.Expect('grandchild text u000D', 'ok <b><c>x\u000Dy</c></b>');
        Observer.Expect('child in namespace text u0009', 'ok <b xmlns="urn:n">x\u0009y</b>');
        Observer.Expect('child in namespace text u000A', 'ok <b xmlns="urn:n">x\u000Ay</b>');
        Observer.Expect('child in namespace text u000D', 'ok <b xmlns="urn:n">x\u000Dy</b>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_InnerXml_ChildElementMarkup_ReferenceOnlyInAttribute()
    begin
        Initialize();

        Observer.Observe('child comment u0001', ShapeInnerXml('child comment', 1));
        Observer.Observe('child comment u001F', ShapeInnerXml('child comment', 31));
        Observer.Observe('child comment uFFFE', ShapeInnerXml('child comment', 65534));
        Observer.Observe('child CDATA u0001', ShapeInnerXml('child CDATA', 1));
        Observer.Observe('child CDATA u001F', ShapeInnerXml('child CDATA', 31));
        Observer.Observe('child CDATA uFFFE', ShapeInnerXml('child CDATA', 65534));
        Observer.Observe('child PI u0001', ShapeInnerXml('child PI', 1));
        Observer.Observe('child PI u001F', ShapeInnerXml('child PI', 31));
        Observer.Observe('child PI uFFFE', ShapeInnerXml('child PI', 65534));
        Observer.Observe('child attribute u0001', ShapeInnerXml('child attribute', 1));
        Observer.Observe('child attribute u001F', ShapeInnerXml('child attribute', 31));
        Observer.Observe('child attribute uFFFE', ShapeInnerXml('child attribute', 65534));
        Observer.Expect('child comment u0001', 'ok <b><!--x\u0001y--></b>');
        Observer.Expect('child comment u001F', 'ok <b><!--x\u001Fy--></b>');
        Observer.Expect('child comment uFFFE', 'ok <b><!--x\uFFFEy--></b>');
        Observer.Expect('child CDATA u0001', 'ok <b><![CDATA[x\u0001y]]></b>');
        Observer.Expect('child CDATA u001F', 'ok <b><![CDATA[x\u001Fy]]></b>');
        Observer.Expect('child CDATA uFFFE', 'ok <b><![CDATA[x\uFFFEy]]></b>');
        Observer.Expect('child PI u0001', 'ok <b><?t x\u0001y?></b>');
        Observer.Expect('child PI u001F', 'ok <b><?t x\u001Fy?></b>');
        Observer.Expect('child PI uFFFE', 'ok <b><?t x\uFFFEy?></b>');
        Observer.Expect('child attribute u0001', 'ok <b k="x&#x1;y" />');
        Observer.Expect('child attribute u001F', 'ok <b k="x&#x1F;y" />');
        Observer.Expect('child attribute uFFFE', 'ok <b k="x&#xFFFE;y" />');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_InnerXml_ChildElementMarkup_LineEndReferenceOnlyInAttribute()
    begin
        Initialize();

        Observer.Observe('child comment u0009', ShapeInnerXml('child comment', 9));
        Observer.Observe('child comment u000A', ShapeInnerXml('child comment', 10));
        Observer.Observe('child comment u000D', ShapeInnerXml('child comment', 13));
        Observer.Observe('child CDATA u0009', ShapeInnerXml('child CDATA', 9));
        Observer.Observe('child CDATA u000A', ShapeInnerXml('child CDATA', 10));
        Observer.Observe('child CDATA u000D', ShapeInnerXml('child CDATA', 13));
        Observer.Observe('child PI u0009', ShapeInnerXml('child PI', 9));
        Observer.Observe('child PI u000A', ShapeInnerXml('child PI', 10));
        Observer.Observe('child PI u000D', ShapeInnerXml('child PI', 13));
        Observer.Observe('child attribute u0009', ShapeInnerXml('child attribute', 9));
        Observer.Observe('child attribute u000A', ShapeInnerXml('child attribute', 10));
        Observer.Observe('child attribute u000D', ShapeInnerXml('child attribute', 13));
        Observer.Expect('child comment u0009', 'ok <b><!--x\u0009y--></b>');
        Observer.Expect('child comment u000A', 'ok <b><!--x\u000Ay--></b>');
        Observer.Expect('child comment u000D', 'ok <b><!--x\u000Dy--></b>');
        Observer.Expect('child CDATA u0009', 'ok <b><![CDATA[x\u0009y]]></b>');
        Observer.Expect('child CDATA u000A', 'ok <b><![CDATA[x\u000Ay]]></b>');
        Observer.Expect('child CDATA u000D', 'ok <b><![CDATA[x\u000Dy]]></b>');
        Observer.Expect('child PI u0009', 'ok <b><?t x\u0009y?></b>');
        Observer.Expect('child PI u000A', 'ok <b><?t x\u000Ay?></b>');
        Observer.Expect('child PI u000D', 'ok <b><?t x\u000Dy?></b>');
        Observer.Expect('child attribute u0009', 'ok <b k="x\u0009y" />');
        Observer.Expect('child attribute u000A', 'ok <b k="x&#xA;y" />');
        Observer.Expect('child attribute u000D', 'ok <b k="x&#xD;y" />');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_InnerXml_AttributeOfDescendant_WritesForbiddenCharAsReference()
    begin
        Initialize();

        Observer.Observe('grandchild attribute u0001', ShapeInnerXml('grandchild attribute', 1));
        Observer.Observe('grandchild attribute u001F', ShapeInnerXml('grandchild attribute', 31));
        Observer.Observe('grandchild attribute uFFFE', ShapeInnerXml('grandchild attribute', 65534));
        Observer.Observe('text then child attribute u0001', ShapeInnerXml('text then child attribute', 1));
        Observer.Observe('text then child attribute u001F', ShapeInnerXml('text then child attribute', 31));
        Observer.Observe('text then child attribute uFFFE', ShapeInnerXml('text then child attribute', 65534));
        Observer.Observe('element then child attribute u0001', ShapeInnerXml('element then child attribute', 1));
        Observer.Observe('element then child attribute u001F', ShapeInnerXml('element then child attribute', 31));
        Observer.Observe('element then child attribute uFFFE', ShapeInnerXml('element then child attribute', 65534));
        Observer.Observe('child attribute then text u0001', ShapeInnerXml('child attribute then text', 1));
        Observer.Observe('child attribute then text u001F', ShapeInnerXml('child attribute then text', 31));
        Observer.Observe('child attribute then text uFFFE', ShapeInnerXml('child attribute then text', 65534));
        Observer.Observe('child in namespace attribute u0001', ShapeInnerXml('child in namespace attribute', 1));
        Observer.Observe('child in namespace attribute u001F', ShapeInnerXml('child in namespace attribute', 31));
        Observer.Observe('child in namespace attribute uFFFE', ShapeInnerXml('child in namespace attribute', 65534));
        Observer.Observe('grandchild without namespace attribute u0001', ShapeInnerXml('grandchild without namespace attribute', 1));
        Observer.Observe('grandchild without namespace attribute u001F', ShapeInnerXml('grandchild without namespace attribute', 31));
        Observer.Observe('grandchild without namespace attribute uFFFE', ShapeInnerXml('grandchild without namespace attribute', 65534));
        Observer.Expect('grandchild attribute u0001', 'ok <b><c k="x&#x1;y" /></b>');
        Observer.Expect('grandchild attribute u001F', 'ok <b><c k="x&#x1F;y" /></b>');
        Observer.Expect('grandchild attribute uFFFE', 'ok <b><c k="x&#xFFFE;y" /></b>');
        Observer.Expect('text then child attribute u0001', 'ok t<b k="x&#x1;y" />');
        Observer.Expect('text then child attribute u001F', 'ok t<b k="x&#x1F;y" />');
        Observer.Expect('text then child attribute uFFFE', 'ok t<b k="x&#xFFFE;y" />');
        Observer.Expect('element then child attribute u0001', 'ok <e /><b k="x&#x1;y" />');
        Observer.Expect('element then child attribute u001F', 'ok <e /><b k="x&#x1F;y" />');
        Observer.Expect('element then child attribute uFFFE', 'ok <e /><b k="x&#xFFFE;y" />');
        Observer.Expect('child attribute then text u0001', 'ok <b k="x&#x1;y" />t');
        Observer.Expect('child attribute then text u001F', 'ok <b k="x&#x1F;y" />t');
        Observer.Expect('child attribute then text uFFFE', 'ok <b k="x&#xFFFE;y" />t');
        Observer.Expect('child in namespace attribute u0001', 'ok <b k="x&#x1;y" xmlns="urn:n" />');
        Observer.Expect('child in namespace attribute u001F', 'ok <b k="x&#x1F;y" xmlns="urn:n" />');
        Observer.Expect('child in namespace attribute uFFFE', 'ok <b k="x&#xFFFE;y" xmlns="urn:n" />');
        Observer.Expect('grandchild without namespace attribute u0001', 'ok <b xmlns="urn:n"><c k="x&#x1;y" xmlns="" /></b>');
        Observer.Expect('grandchild without namespace attribute u001F', 'ok <b xmlns="urn:n"><c k="x&#x1F;y" xmlns="" /></b>');
        Observer.Expect('grandchild without namespace attribute uFFFE', 'ok <b xmlns="urn:n"><c k="x&#xFFFE;y" xmlns="" /></b>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_InnerXml_AttributeOfDescendant_KeepsTabWritesLineEndAsReference()
    begin
        Initialize();

        Observer.Observe('grandchild attribute u0009', ShapeInnerXml('grandchild attribute', 9));
        Observer.Observe('grandchild attribute u000A', ShapeInnerXml('grandchild attribute', 10));
        Observer.Observe('grandchild attribute u000D', ShapeInnerXml('grandchild attribute', 13));
        Observer.Observe('text then child attribute u0009', ShapeInnerXml('text then child attribute', 9));
        Observer.Observe('text then child attribute u000A', ShapeInnerXml('text then child attribute', 10));
        Observer.Observe('text then child attribute u000D', ShapeInnerXml('text then child attribute', 13));
        Observer.Observe('element then child attribute u0009', ShapeInnerXml('element then child attribute', 9));
        Observer.Observe('element then child attribute u000A', ShapeInnerXml('element then child attribute', 10));
        Observer.Observe('element then child attribute u000D', ShapeInnerXml('element then child attribute', 13));
        Observer.Observe('child attribute then text u0009', ShapeInnerXml('child attribute then text', 9));
        Observer.Observe('child attribute then text u000A', ShapeInnerXml('child attribute then text', 10));
        Observer.Observe('child attribute then text u000D', ShapeInnerXml('child attribute then text', 13));
        Observer.Observe('child in namespace attribute u0009', ShapeInnerXml('child in namespace attribute', 9));
        Observer.Observe('child in namespace attribute u000A', ShapeInnerXml('child in namespace attribute', 10));
        Observer.Observe('child in namespace attribute u000D', ShapeInnerXml('child in namespace attribute', 13));
        Observer.Observe('grandchild without namespace attribute u0009', ShapeInnerXml('grandchild without namespace attribute', 9));
        Observer.Observe('grandchild without namespace attribute u000A', ShapeInnerXml('grandchild without namespace attribute', 10));
        Observer.Observe('grandchild without namespace attribute u000D', ShapeInnerXml('grandchild without namespace attribute', 13));
        Observer.Expect('grandchild attribute u0009', 'ok <b><c k="x\u0009y" /></b>');
        Observer.Expect('grandchild attribute u000A', 'ok <b><c k="x&#xA;y" /></b>');
        Observer.Expect('grandchild attribute u000D', 'ok <b><c k="x&#xD;y" /></b>');
        Observer.Expect('text then child attribute u0009', 'ok t<b k="x\u0009y" />');
        Observer.Expect('text then child attribute u000A', 'ok t<b k="x&#xA;y" />');
        Observer.Expect('text then child attribute u000D', 'ok t<b k="x&#xD;y" />');
        Observer.Expect('element then child attribute u0009', 'ok <e /><b k="x\u0009y" />');
        Observer.Expect('element then child attribute u000A', 'ok <e /><b k="x&#xA;y" />');
        Observer.Expect('element then child attribute u000D', 'ok <e /><b k="x&#xD;y" />');
        Observer.Expect('child attribute then text u0009', 'ok <b k="x\u0009y" />t');
        Observer.Expect('child attribute then text u000A', 'ok <b k="x&#xA;y" />t');
        Observer.Expect('child attribute then text u000D', 'ok <b k="x&#xD;y" />t');
        Observer.Expect('child in namespace attribute u0009', 'ok <b k="x\u0009y" xmlns="urn:n" />');
        Observer.Expect('child in namespace attribute u000A', 'ok <b k="x&#xA;y" xmlns="urn:n" />');
        Observer.Expect('child in namespace attribute u000D', 'ok <b k="x&#xD;y" xmlns="urn:n" />');
        Observer.Expect('grandchild without namespace attribute u0009', 'ok <b xmlns="urn:n"><c k="x\u0009y" xmlns="" /></b>');
        Observer.Expect('grandchild without namespace attribute u000A', 'ok <b xmlns="urn:n"><c k="x&#xA;y" xmlns="" /></b>');
        Observer.Expect('grandchild without namespace attribute u000D', 'ok <b xmlns="urn:n"><c k="x&#xD;y" xmlns="" /></b>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_InnerXml_AttributeBesideCommentCDataPI_WritesForbiddenCharAsReference()
    begin
        Initialize();

        Observer.Observe('comment then child attribute u0001', ShapeInnerXml('comment then child attribute', 1));
        Observer.Observe('comment then child attribute u001F', ShapeInnerXml('comment then child attribute', 31));
        Observer.Observe('comment then child attribute uFFFE', ShapeInnerXml('comment then child attribute', 65534));
        Observer.Observe('child attribute then comment u0001', ShapeInnerXml('child attribute then comment', 1));
        Observer.Observe('child attribute then comment u001F', ShapeInnerXml('child attribute then comment', 31));
        Observer.Observe('child attribute then comment uFFFE', ShapeInnerXml('child attribute then comment', 65534));
        Observer.Observe('CDATA then child attribute u0001', ShapeInnerXml('CDATA then child attribute', 1));
        Observer.Observe('CDATA then child attribute u001F', ShapeInnerXml('CDATA then child attribute', 31));
        Observer.Observe('CDATA then child attribute uFFFE', ShapeInnerXml('CDATA then child attribute', 65534));
        Observer.Observe('child attribute then CDATA u0001', ShapeInnerXml('child attribute then CDATA', 1));
        Observer.Observe('child attribute then CDATA u001F', ShapeInnerXml('child attribute then CDATA', 31));
        Observer.Observe('child attribute then CDATA uFFFE', ShapeInnerXml('child attribute then CDATA', 65534));
        Observer.Observe('PI then child attribute u0001', ShapeInnerXml('PI then child attribute', 1));
        Observer.Observe('PI then child attribute u001F', ShapeInnerXml('PI then child attribute', 31));
        Observer.Observe('PI then child attribute uFFFE', ShapeInnerXml('PI then child attribute', 65534));
        Observer.Observe('child attribute then PI u0001', ShapeInnerXml('child attribute then PI', 1));
        Observer.Observe('child attribute then PI u001F', ShapeInnerXml('child attribute then PI', 31));
        Observer.Observe('child attribute then PI uFFFE', ShapeInnerXml('child attribute then PI', 65534));
        Observer.Expect('comment then child attribute u0001', 'ok <!--c--><b k="x&#x1;y" />');
        Observer.Expect('comment then child attribute u001F', 'ok <!--c--><b k="x&#x1F;y" />');
        Observer.Expect('comment then child attribute uFFFE', 'ok <!--c--><b k="x&#xFFFE;y" />');
        Observer.Expect('child attribute then comment u0001', 'ok <b k="x&#x1;y" /><!--c-->');
        Observer.Expect('child attribute then comment u001F', 'ok <b k="x&#x1F;y" /><!--c-->');
        Observer.Expect('child attribute then comment uFFFE', 'ok <b k="x&#xFFFE;y" /><!--c-->');
        Observer.Expect('CDATA then child attribute u0001', 'ok <![CDATA[d]]><b k="x&#x1;y" />');
        Observer.Expect('CDATA then child attribute u001F', 'ok <![CDATA[d]]><b k="x&#x1F;y" />');
        Observer.Expect('CDATA then child attribute uFFFE', 'ok <![CDATA[d]]><b k="x&#xFFFE;y" />');
        Observer.Expect('child attribute then CDATA u0001', 'ok <b k="x&#x1;y" /><![CDATA[d]]>');
        Observer.Expect('child attribute then CDATA u001F', 'ok <b k="x&#x1F;y" /><![CDATA[d]]>');
        Observer.Expect('child attribute then CDATA uFFFE', 'ok <b k="x&#xFFFE;y" /><![CDATA[d]]>');
        Observer.Expect('PI then child attribute u0001', 'ok <?t p?><b k="x&#x1;y" />');
        Observer.Expect('PI then child attribute u001F', 'ok <?t p?><b k="x&#x1F;y" />');
        Observer.Expect('PI then child attribute uFFFE', 'ok <?t p?><b k="x&#xFFFE;y" />');
        Observer.Expect('child attribute then PI u0001', 'ok <b k="x&#x1;y" /><?t p?>');
        Observer.Expect('child attribute then PI u001F', 'ok <b k="x&#x1F;y" /><?t p?>');
        Observer.Expect('child attribute then PI uFFFE', 'ok <b k="x&#xFFFE;y" /><?t p?>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_InnerXml_AttributeBesideCommentCDataPI_KeepsTabWritesLineEndAsReference()
    begin
        Initialize();

        Observer.Observe('comment then child attribute u0009', ShapeInnerXml('comment then child attribute', 9));
        Observer.Observe('comment then child attribute u000A', ShapeInnerXml('comment then child attribute', 10));
        Observer.Observe('comment then child attribute u000D', ShapeInnerXml('comment then child attribute', 13));
        Observer.Observe('child attribute then comment u0009', ShapeInnerXml('child attribute then comment', 9));
        Observer.Observe('child attribute then comment u000A', ShapeInnerXml('child attribute then comment', 10));
        Observer.Observe('child attribute then comment u000D', ShapeInnerXml('child attribute then comment', 13));
        Observer.Observe('CDATA then child attribute u0009', ShapeInnerXml('CDATA then child attribute', 9));
        Observer.Observe('CDATA then child attribute u000A', ShapeInnerXml('CDATA then child attribute', 10));
        Observer.Observe('CDATA then child attribute u000D', ShapeInnerXml('CDATA then child attribute', 13));
        Observer.Observe('child attribute then CDATA u0009', ShapeInnerXml('child attribute then CDATA', 9));
        Observer.Observe('child attribute then CDATA u000A', ShapeInnerXml('child attribute then CDATA', 10));
        Observer.Observe('child attribute then CDATA u000D', ShapeInnerXml('child attribute then CDATA', 13));
        Observer.Observe('PI then child attribute u0009', ShapeInnerXml('PI then child attribute', 9));
        Observer.Observe('PI then child attribute u000A', ShapeInnerXml('PI then child attribute', 10));
        Observer.Observe('PI then child attribute u000D', ShapeInnerXml('PI then child attribute', 13));
        Observer.Observe('child attribute then PI u0009', ShapeInnerXml('child attribute then PI', 9));
        Observer.Observe('child attribute then PI u000A', ShapeInnerXml('child attribute then PI', 10));
        Observer.Observe('child attribute then PI u000D', ShapeInnerXml('child attribute then PI', 13));
        Observer.Expect('comment then child attribute u0009', 'ok <!--c--><b k="x\u0009y" />');
        Observer.Expect('comment then child attribute u000A', 'ok <!--c--><b k="x&#xA;y" />');
        Observer.Expect('comment then child attribute u000D', 'ok <!--c--><b k="x&#xD;y" />');
        Observer.Expect('child attribute then comment u0009', 'ok <b k="x\u0009y" /><!--c-->');
        Observer.Expect('child attribute then comment u000A', 'ok <b k="x&#xA;y" /><!--c-->');
        Observer.Expect('child attribute then comment u000D', 'ok <b k="x&#xD;y" /><!--c-->');
        Observer.Expect('CDATA then child attribute u0009', 'ok <![CDATA[d]]><b k="x\u0009y" />');
        Observer.Expect('CDATA then child attribute u000A', 'ok <![CDATA[d]]><b k="x&#xA;y" />');
        Observer.Expect('CDATA then child attribute u000D', 'ok <![CDATA[d]]><b k="x&#xD;y" />');
        Observer.Expect('child attribute then CDATA u0009', 'ok <b k="x\u0009y" /><![CDATA[d]]>');
        Observer.Expect('child attribute then CDATA u000A', 'ok <b k="x&#xA;y" /><![CDATA[d]]>');
        Observer.Expect('child attribute then CDATA u000D', 'ok <b k="x&#xD;y" /><![CDATA[d]]>');
        Observer.Expect('PI then child attribute u0009', 'ok <?t p?><b k="x\u0009y" />');
        Observer.Expect('PI then child attribute u000A', 'ok <?t p?><b k="x&#xA;y" />');
        Observer.Expect('PI then child attribute u000D', 'ok <?t p?><b k="x&#xD;y" />');
        Observer.Expect('child attribute then PI u0009', 'ok <b k="x\u0009y" /><?t p?>');
        Observer.Expect('child attribute then PI u000A', 'ok <b k="x&#xA;y" /><?t p?>');
        Observer.Expect('child attribute then PI u000D', 'ok <b k="x&#xD;y" /><?t p?>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_InnerXml_AttributeBesideElementAttributeText_WritesForbiddenCharAsReference()
    begin
        Initialize();

        Observer.Observe('child attribute then element u0001', ShapeInnerXml('child attribute then element', 1));
        Observer.Observe('child attribute then element u001F', ShapeInnerXml('child attribute then element', 31));
        Observer.Observe('child attribute then element uFFFE', ShapeInnerXml('child attribute then element', 65534));
        Observer.Observe('two child attributes u0001', ShapeInnerXml('two child attributes', 1));
        Observer.Observe('two child attributes u001F', ShapeInnerXml('two child attributes', 31));
        Observer.Observe('two child attributes uFFFE', ShapeInnerXml('two child attributes', 65534));
        Observer.Observe('two attributes of a child u0001', ShapeInnerXml('two attributes of a child', 1));
        Observer.Observe('two attributes of a child u001F', ShapeInnerXml('two attributes of a child', 31));
        Observer.Observe('two attributes of a child uFFFE', ShapeInnerXml('two attributes of a child', 65534));
        Observer.Observe('child attribute and text u0001', ShapeInnerXml('child attribute and text', 1));
        Observer.Observe('child attribute and text u001F', ShapeInnerXml('child attribute and text', 31));
        Observer.Observe('child attribute and text uFFFE', ShapeInnerXml('child attribute and text', 65534));
        Observer.Expect('child attribute then element u0001', 'ok <b k="x&#x1;y" /><e />');
        Observer.Expect('child attribute then element u001F', 'ok <b k="x&#x1F;y" /><e />');
        Observer.Expect('child attribute then element uFFFE', 'ok <b k="x&#xFFFE;y" /><e />');
        Observer.Expect('two child attributes u0001', 'ok <b k="x&#x1;y" /><b k="x&#x1;y" />');
        Observer.Expect('two child attributes u001F', 'ok <b k="x&#x1F;y" /><b k="x&#x1F;y" />');
        Observer.Expect('two child attributes uFFFE', 'ok <b k="x&#xFFFE;y" /><b k="x&#xFFFE;y" />');
        Observer.Expect('two attributes of a child u0001', 'ok <b k="x&#x1;y" m="x&#x1;y" />');
        Observer.Expect('two attributes of a child u001F', 'ok <b k="x&#x1F;y" m="x&#x1F;y" />');
        Observer.Expect('two attributes of a child uFFFE', 'ok <b k="x&#xFFFE;y" m="x&#xFFFE;y" />');
        Observer.Expect('child attribute and text u0001', 'ok <b k="x&#x1;y">x&#x1;y</b>');
        Observer.Expect('child attribute and text u001F', 'ok <b k="x&#x1F;y">x&#x1F;y</b>');
        Observer.Expect('child attribute and text uFFFE', 'ok <b k="x&#xFFFE;y">x&#xFFFE;y</b>');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_InnerXml_AttributeBesideElementAttributeText_KeepsTabWritesLineEndAsReference()
    begin
        Initialize();

        Observer.Observe('child attribute then element u0009', ShapeInnerXml('child attribute then element', 9));
        Observer.Observe('child attribute then element u000A', ShapeInnerXml('child attribute then element', 10));
        Observer.Observe('child attribute then element u000D', ShapeInnerXml('child attribute then element', 13));
        Observer.Observe('two child attributes u0009', ShapeInnerXml('two child attributes', 9));
        Observer.Observe('two child attributes u000A', ShapeInnerXml('two child attributes', 10));
        Observer.Observe('two child attributes u000D', ShapeInnerXml('two child attributes', 13));
        Observer.Observe('two attributes of a child u0009', ShapeInnerXml('two attributes of a child', 9));
        Observer.Observe('two attributes of a child u000A', ShapeInnerXml('two attributes of a child', 10));
        Observer.Observe('two attributes of a child u000D', ShapeInnerXml('two attributes of a child', 13));
        Observer.Observe('child attribute and text u0009', ShapeInnerXml('child attribute and text', 9));
        Observer.Observe('child attribute and text u000A', ShapeInnerXml('child attribute and text', 10));
        Observer.Observe('child attribute and text u000D', ShapeInnerXml('child attribute and text', 13));
        Observer.Expect('child attribute then element u0009', 'ok <b k="x\u0009y" /><e />');
        Observer.Expect('child attribute then element u000A', 'ok <b k="x&#xA;y" /><e />');
        Observer.Expect('child attribute then element u000D', 'ok <b k="x&#xD;y" /><e />');
        Observer.Expect('two child attributes u0009', 'ok <b k="x\u0009y" /><b k="x\u0009y" />');
        Observer.Expect('two child attributes u000A', 'ok <b k="x&#xA;y" /><b k="x&#xA;y" />');
        Observer.Expect('two child attributes u000D', 'ok <b k="x&#xD;y" /><b k="x&#xD;y" />');
        Observer.Expect('two attributes of a child u0009', 'ok <b k="x\u0009y" m="x\u0009y" />');
        Observer.Expect('two attributes of a child u000A', 'ok <b k="x&#xA;y" m="x&#xA;y" />');
        Observer.Expect('two attributes of a child u000D', 'ok <b k="x&#xD;y" m="x&#xD;y" />');
        Observer.Expect('child attribute and text u0009', 'ok <b k="x\u0009y">x\u0009y</b>');
        Observer.Expect('child attribute and text u000A', 'ok <b k="x&#xA;y">x\u000Ay</b>');
        Observer.Expect('child attribute and text u000D', 'ok <b k="x&#xD;y">x\u000Dy</b>');
        Observer.Verify();
    end;
}
