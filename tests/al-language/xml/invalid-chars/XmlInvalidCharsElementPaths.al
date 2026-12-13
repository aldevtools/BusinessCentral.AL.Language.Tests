// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Xml Invalid Chars Helper (96920)
// Probe: measured on local BC 27.5, 28.5 and 29.0 service tiers (al-runner issue 10199); every literal asserted below is what those tiers produced. The corpus CI matrix checks the same versions.
// Facts: element text with each character class, written on every path of Xml Invalid Chars Paths. Every WriteTo path raises Argument for every forbidden character and writes every allowed one. InnerXml writes the forbidden characters below U+D800 and U+FFFE/U+FFFF as character references (&#x1; ...). Not asserted: InnerXml of element text with a lone surrogate (U+D800 or U+DC00) fails the test with "Unexpected CLR exception thrown.: System.ArgumentException" that neither asserterror nor a TryFunction catches.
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
}
