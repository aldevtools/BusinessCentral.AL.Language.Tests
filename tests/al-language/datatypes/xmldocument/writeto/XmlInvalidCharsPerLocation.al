// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Xml Invalid Chars Helper (96920)
// Probe: measured on local BC 27.5, 28.5 and 29.0 service tiers (al-runner issue 10199); every literal asserted below is what those tiers produced. The corpus CI matrix checks the same versions.
// Facts: XmlDocument.WriteTo(Text) for each character class at each location. A character XML 1.0 forbids (U+0001, U+0008, U+000B, U+000C, U+001F, U+FFFE, U+FFFF, a lone high or low surrogate) in element text, a text node, an attribute value (SetAttribute or XmlAttribute), a comment, CDATA, processing-instruction data or a namespace URI is accepted when the node is created and WriteTo raises: code Argument, text "Exception of type ...NavNCLArgumentException was thrown.". TAB, LF, CR, U+007F, U+0085, U+D7FF, U+E000, U+FFFD and a surrogate pair are written (LF and CR in text become CR LF; in attribute values TAB, LF, CR become &#x9; &#xA; &#xD;). In an element, attribute or processing-instruction name, every one of these characters raises at Create: code Xml:Xml, text "The following exception was encountered when processing XML data: ...cannot be included in a name.".
// BC versions: 27.5, 28.5, 29.0

codeunit 96921 "Xml Invalid Chars Location"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "Xml Invalid Chars Helper";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure ElemText_Disallowed_DocWriteToText()
    begin
        Observer.Observe('u0001', Helper.Cell(1, 1, 1));
        Observer.Observe('u0008', Helper.Cell(1, 8, 1));
        Observer.Observe('u000B', Helper.Cell(1, 11, 1));
        Observer.Observe('u000C', Helper.Cell(1, 12, 1));
        Observer.Observe('u001F', Helper.Cell(1, 31, 1));
        Observer.Observe('uFFFE', Helper.Cell(1, 65534, 1));
        Observer.Observe('uFFFF', Helper.Cell(1, 65535, 1));
        Observer.Observe('uD800', Helper.Cell(1, 55296, 1));
        Observer.Observe('uDC00', Helper.Cell(1, 56320, 1));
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
    procedure ElemText_Allowed_DocWriteToText()
    begin
        Observer.Observe('u0009', Helper.Cell(1, 9, 1));
        Observer.Observe('u000A', Helper.Cell(1, 10, 1));
        Observer.Observe('u000D', Helper.Cell(1, 13, 1));
        Observer.Observe('u007F', Helper.Cell(1, 127, 1));
        Observer.Observe('u0085', Helper.Cell(1, 133, 1));
        Observer.Observe('uD7FF', Helper.Cell(1, 55295, 1));
        Observer.Observe('uE000', Helper.Cell(1, 57344, 1));
        Observer.Observe('uFFFD', Helper.Cell(1, 65533, 1));
        Observer.Observe('pair', Helper.Cell(1, -1, 1));
        Observer.Expect('u0009', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u0009y</a>');
        Observer.Expect('u000A', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u000D\u000Ay</a>');
        Observer.Expect('u000D', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u000D\u000Ay</a>');
        Observer.Expect('u007F', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u007Fy</a>');
        Observer.Expect('u0085', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u0085y</a>');
        Observer.Expect('uD7FF', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\uD7FFy</a>');
        Observer.Expect('uE000', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\uE000y</a>');
        Observer.Expect('uFFFD', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\uFFFDy</a>');
        Observer.Expect('pair', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\uD83D\uDE00y</a>');
        Observer.Verify();
    end;

    [Test]
    procedure TextNode_Disallowed_DocWriteToText()
    begin
        Observer.Observe('u0001', Helper.Cell(2, 1, 1));
        Observer.Observe('u0008', Helper.Cell(2, 8, 1));
        Observer.Observe('u000B', Helper.Cell(2, 11, 1));
        Observer.Observe('u000C', Helper.Cell(2, 12, 1));
        Observer.Observe('u001F', Helper.Cell(2, 31, 1));
        Observer.Observe('uFFFE', Helper.Cell(2, 65534, 1));
        Observer.Observe('uFFFF', Helper.Cell(2, 65535, 1));
        Observer.Observe('uD800', Helper.Cell(2, 55296, 1));
        Observer.Observe('uDC00', Helper.Cell(2, 56320, 1));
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
    procedure TextNode_Allowed_DocWriteToText()
    begin
        Observer.Observe('u0009', Helper.Cell(2, 9, 1));
        Observer.Observe('u000A', Helper.Cell(2, 10, 1));
        Observer.Observe('u000D', Helper.Cell(2, 13, 1));
        Observer.Observe('u007F', Helper.Cell(2, 127, 1));
        Observer.Observe('u0085', Helper.Cell(2, 133, 1));
        Observer.Observe('uD7FF', Helper.Cell(2, 55295, 1));
        Observer.Observe('uE000', Helper.Cell(2, 57344, 1));
        Observer.Observe('uFFFD', Helper.Cell(2, 65533, 1));
        Observer.Observe('pair', Helper.Cell(2, -1, 1));
        Observer.Expect('u0009', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u0009y</a>');
        Observer.Expect('u000A', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u000D\u000Ay</a>');
        Observer.Expect('u000D', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u000D\u000Ay</a>');
        Observer.Expect('u007F', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u007Fy</a>');
        Observer.Expect('u0085', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u0085y</a>');
        Observer.Expect('uD7FF', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\uD7FFy</a>');
        Observer.Expect('uE000', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\uE000y</a>');
        Observer.Expect('uFFFD', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\uFFFDy</a>');
        Observer.Expect('pair', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\uD83D\uDE00y</a>');
        Observer.Verify();
    end;

    [Test]
    procedure SetAttrValue_Disallowed_DocWriteToText()
    begin
        Observer.Observe('u0001', Helper.Cell(3, 1, 1));
        Observer.Observe('u0008', Helper.Cell(3, 8, 1));
        Observer.Observe('u000B', Helper.Cell(3, 11, 1));
        Observer.Observe('u000C', Helper.Cell(3, 12, 1));
        Observer.Observe('u001F', Helper.Cell(3, 31, 1));
        Observer.Observe('uFFFE', Helper.Cell(3, 65534, 1));
        Observer.Observe('uFFFF', Helper.Cell(3, 65535, 1));
        Observer.Observe('uD800', Helper.Cell(3, 55296, 1));
        Observer.Observe('uDC00', Helper.Cell(3, 56320, 1));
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
    procedure SetAttrValue_Allowed_DocWriteToText()
    begin
        Observer.Observe('u0009', Helper.Cell(3, 9, 1));
        Observer.Observe('u000A', Helper.Cell(3, 10, 1));
        Observer.Observe('u000D', Helper.Cell(3, 13, 1));
        Observer.Observe('u007F', Helper.Cell(3, 127, 1));
        Observer.Observe('u0085', Helper.Cell(3, 133, 1));
        Observer.Observe('uD7FF', Helper.Cell(3, 55295, 1));
        Observer.Observe('uE000', Helper.Cell(3, 57344, 1));
        Observer.Observe('uFFFD', Helper.Cell(3, 65533, 1));
        Observer.Observe('pair', Helper.Cell(3, -1, 1));
        Observer.Expect('u0009', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x&#x9;y" />');
        Observer.Expect('u000A', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x&#xA;y" />');
        Observer.Expect('u000D', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x&#xD;y" />');
        Observer.Expect('u007F', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x\u007Fy" />');
        Observer.Expect('u0085', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x\u0085y" />');
        Observer.Expect('uD7FF', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x\uD7FFy" />');
        Observer.Expect('uE000', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x\uE000y" />');
        Observer.Expect('uFFFD', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x\uFFFDy" />');
        Observer.Expect('pair', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x\uD83D\uDE00y" />');
        Observer.Verify();
    end;

    [Test]
    procedure AttrValue_Disallowed_DocWriteToText()
    begin
        Observer.Observe('u0001', Helper.Cell(4, 1, 1));
        Observer.Observe('u0008', Helper.Cell(4, 8, 1));
        Observer.Observe('u000B', Helper.Cell(4, 11, 1));
        Observer.Observe('u000C', Helper.Cell(4, 12, 1));
        Observer.Observe('u001F', Helper.Cell(4, 31, 1));
        Observer.Observe('uFFFE', Helper.Cell(4, 65534, 1));
        Observer.Observe('uFFFF', Helper.Cell(4, 65535, 1));
        Observer.Observe('uD800', Helper.Cell(4, 55296, 1));
        Observer.Observe('uDC00', Helper.Cell(4, 56320, 1));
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
    procedure AttrValue_Allowed_DocWriteToText()
    begin
        Observer.Observe('u0009', Helper.Cell(4, 9, 1));
        Observer.Observe('u000A', Helper.Cell(4, 10, 1));
        Observer.Observe('u000D', Helper.Cell(4, 13, 1));
        Observer.Observe('u007F', Helper.Cell(4, 127, 1));
        Observer.Observe('u0085', Helper.Cell(4, 133, 1));
        Observer.Observe('uD7FF', Helper.Cell(4, 55295, 1));
        Observer.Observe('uE000', Helper.Cell(4, 57344, 1));
        Observer.Observe('uFFFD', Helper.Cell(4, 65533, 1));
        Observer.Observe('pair', Helper.Cell(4, -1, 1));
        Observer.Expect('u0009', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x&#x9;y" />');
        Observer.Expect('u000A', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x&#xA;y" />');
        Observer.Expect('u000D', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x&#xD;y" />');
        Observer.Expect('u007F', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x\u007Fy" />');
        Observer.Expect('u0085', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x\u0085y" />');
        Observer.Expect('uD7FF', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x\uD7FFy" />');
        Observer.Expect('uE000', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x\uE000y" />');
        Observer.Expect('uFFFD', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x\uFFFDy" />');
        Observer.Expect('pair', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a b="x\uD83D\uDE00y" />');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_Disallowed_DocWriteToText()
    begin
        Observer.Observe('u0001', Helper.Cell(5, 1, 1));
        Observer.Observe('u0008', Helper.Cell(5, 8, 1));
        Observer.Observe('u000B', Helper.Cell(5, 11, 1));
        Observer.Observe('u000C', Helper.Cell(5, 12, 1));
        Observer.Observe('u001F', Helper.Cell(5, 31, 1));
        Observer.Observe('uFFFE', Helper.Cell(5, 65534, 1));
        Observer.Observe('uFFFF', Helper.Cell(5, 65535, 1));
        Observer.Observe('uD800', Helper.Cell(5, 55296, 1));
        Observer.Observe('uDC00', Helper.Cell(5, 56320, 1));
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
    procedure Comment_Allowed_DocWriteToText()
    begin
        Observer.Observe('u0009', Helper.Cell(5, 9, 1));
        Observer.Observe('u000A', Helper.Cell(5, 10, 1));
        Observer.Observe('u000D', Helper.Cell(5, 13, 1));
        Observer.Observe('u007F', Helper.Cell(5, 127, 1));
        Observer.Observe('u0085', Helper.Cell(5, 133, 1));
        Observer.Observe('uD7FF', Helper.Cell(5, 55295, 1));
        Observer.Observe('uE000', Helper.Cell(5, 57344, 1));
        Observer.Observe('uFFFD', Helper.Cell(5, 65533, 1));
        Observer.Observe('pair', Helper.Cell(5, -1, 1));
        Observer.Expect('u0009', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <!--x\u0009y-->\u000D\u000A</a>');
        Observer.Expect('u000A', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <!--x\u000D\u000Ay-->\u000D\u000A</a>');
        Observer.Expect('u000D', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <!--x\u000D\u000Ay-->\u000D\u000A</a>');
        Observer.Expect('u007F', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <!--x\u007Fy-->\u000D\u000A</a>');
        Observer.Expect('u0085', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <!--x\u0085y-->\u000D\u000A</a>');
        Observer.Expect('uD7FF', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <!--x\uD7FFy-->\u000D\u000A</a>');
        Observer.Expect('uE000', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <!--x\uE000y-->\u000D\u000A</a>');
        Observer.Expect('uFFFD', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <!--x\uFFFDy-->\u000D\u000A</a>');
        Observer.Expect('pair', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <!--x\uD83D\uDE00y-->\u000D\u000A</a>');
        Observer.Verify();
    end;

    [Test]
    procedure CData_Disallowed_DocWriteToText()
    begin
        Observer.Observe('u0001', Helper.Cell(6, 1, 1));
        Observer.Observe('u0008', Helper.Cell(6, 8, 1));
        Observer.Observe('u000B', Helper.Cell(6, 11, 1));
        Observer.Observe('u000C', Helper.Cell(6, 12, 1));
        Observer.Observe('u001F', Helper.Cell(6, 31, 1));
        Observer.Observe('uFFFE', Helper.Cell(6, 65534, 1));
        Observer.Observe('uFFFF', Helper.Cell(6, 65535, 1));
        Observer.Observe('uD800', Helper.Cell(6, 55296, 1));
        Observer.Observe('uDC00', Helper.Cell(6, 56320, 1));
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
    procedure CData_Allowed_DocWriteToText()
    begin
        Observer.Observe('u0009', Helper.Cell(6, 9, 1));
        Observer.Observe('u000A', Helper.Cell(6, 10, 1));
        Observer.Observe('u000D', Helper.Cell(6, 13, 1));
        Observer.Observe('u007F', Helper.Cell(6, 127, 1));
        Observer.Observe('u0085', Helper.Cell(6, 133, 1));
        Observer.Observe('uD7FF', Helper.Cell(6, 55295, 1));
        Observer.Observe('uE000', Helper.Cell(6, 57344, 1));
        Observer.Observe('uFFFD', Helper.Cell(6, 65533, 1));
        Observer.Observe('pair', Helper.Cell(6, -1, 1));
        Observer.Expect('u0009', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a><![CDATA[x\u0009y]]></a>');
        Observer.Expect('u000A', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a><![CDATA[x\u000D\u000Ay]]></a>');
        Observer.Expect('u000D', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a><![CDATA[x\u000D\u000Ay]]></a>');
        Observer.Expect('u007F', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a><![CDATA[x\u007Fy]]></a>');
        Observer.Expect('u0085', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a><![CDATA[x\u0085y]]></a>');
        Observer.Expect('uD7FF', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a><![CDATA[x\uD7FFy]]></a>');
        Observer.Expect('uE000', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a><![CDATA[x\uE000y]]></a>');
        Observer.Expect('uFFFD', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a><![CDATA[x\uFFFDy]]></a>');
        Observer.Expect('pair', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a><![CDATA[x\uD83D\uDE00y]]></a>');
        Observer.Verify();
    end;

    [Test]
    procedure PIData_Disallowed_DocWriteToText()
    begin
        Observer.Observe('u0001', Helper.Cell(7, 1, 1));
        Observer.Observe('u0008', Helper.Cell(7, 8, 1));
        Observer.Observe('u000B', Helper.Cell(7, 11, 1));
        Observer.Observe('u000C', Helper.Cell(7, 12, 1));
        Observer.Observe('u001F', Helper.Cell(7, 31, 1));
        Observer.Observe('uFFFE', Helper.Cell(7, 65534, 1));
        Observer.Observe('uFFFF', Helper.Cell(7, 65535, 1));
        Observer.Observe('uD800', Helper.Cell(7, 55296, 1));
        Observer.Observe('uDC00', Helper.Cell(7, 56320, 1));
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
    procedure PIData_Allowed_DocWriteToText()
    begin
        Observer.Observe('u0009', Helper.Cell(7, 9, 1));
        Observer.Observe('u000A', Helper.Cell(7, 10, 1));
        Observer.Observe('u000D', Helper.Cell(7, 13, 1));
        Observer.Observe('u007F', Helper.Cell(7, 127, 1));
        Observer.Observe('u0085', Helper.Cell(7, 133, 1));
        Observer.Observe('uD7FF', Helper.Cell(7, 55295, 1));
        Observer.Observe('uE000', Helper.Cell(7, 57344, 1));
        Observer.Observe('uFFFD', Helper.Cell(7, 65533, 1));
        Observer.Observe('pair', Helper.Cell(7, -1, 1));
        Observer.Expect('u0009', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <?t x\u0009y?>\u000D\u000A</a>');
        Observer.Expect('u000A', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <?t x\u000D\u000Ay?>\u000D\u000A</a>');
        Observer.Expect('u000D', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <?t x\u000D\u000Ay?>\u000D\u000A</a>');
        Observer.Expect('u007F', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <?t x\u007Fy?>\u000D\u000A</a>');
        Observer.Expect('u0085', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <?t x\u0085y?>\u000D\u000A</a>');
        Observer.Expect('uD7FF', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <?t x\uD7FFy?>\u000D\u000A</a>');
        Observer.Expect('uE000', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <?t x\uE000y?>\u000D\u000A</a>');
        Observer.Expect('uFFFD', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <?t x\uFFFDy?>\u000D\u000A</a>');
        Observer.Expect('pair', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>\u000D\u000A  <?t x\uD83D\uDE00y?>\u000D\u000A</a>');
        Observer.Verify();
    end;

    [Test]
    procedure ElemName_Disallowed_DocWriteToText()
    begin
        Observer.Observe('u0001', Helper.Cell(8, 1, 1));
        Observer.Observe('u0008', Helper.Cell(8, 8, 1));
        Observer.Observe('u000B', Helper.Cell(8, 11, 1));
        Observer.Observe('u000C', Helper.Cell(8, 12, 1));
        Observer.Observe('u001F', Helper.Cell(8, 31, 1));
        Observer.Observe('uFFFE', Helper.Cell(8, 65534, 1));
        Observer.Observe('uFFFF', Helper.Cell(8, 65535, 1));
        Observer.Observe('uD800', Helper.Cell(8, 55296, 1));
        Observer.Observe('uDC00', Helper.Cell(8, 56320, 1));
        Observer.Expect('u0001', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u0008', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0008'' character, hexadecimal value 0x08, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u000B', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u000B'' character, hexadecimal value 0x0B, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u000C', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u000C'' character, hexadecimal value 0x0C, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u001F', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u001F'' character, hexadecimal value 0x1F, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uFFFE', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uFFFE'' character, hexadecimal value 0xFFFE, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uFFFF', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uFFFF'' character, hexadecimal value 0xFFFF, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uD800', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uD800y'' character, hexadecimal value 0xFFFF2479, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uDC00', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uDC00'' character, hexadecimal value 0xDC00, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Verify();
    end;

    [Test]
    procedure ElemName_Allowed_DocWriteToText()
    begin
        Observer.Observe('u0009', Helper.Cell(8, 9, 1));
        Observer.Observe('u000A', Helper.Cell(8, 10, 1));
        Observer.Observe('u000D', Helper.Cell(8, 13, 1));
        Observer.Observe('u007F', Helper.Cell(8, 127, 1));
        Observer.Observe('u0085', Helper.Cell(8, 133, 1));
        Observer.Observe('uD7FF', Helper.Cell(8, 55295, 1));
        Observer.Observe('uE000', Helper.Cell(8, 57344, 1));
        Observer.Observe('uFFFD', Helper.Cell(8, 65533, 1));
        Observer.Observe('pair', Helper.Cell(8, -1, 1));
        Observer.Expect('u0009', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u000A', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\'' character, hexadecimal value 0x0A, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u000D', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u000D'' character, hexadecimal value 0x0D, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u007F', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u007F'' character, hexadecimal value 0x7F, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u0085', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0085'' character, hexadecimal value 0x85, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uD7FF', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uD7FF'' character, hexadecimal value 0xD7FF, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uE000', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uE000'' character, hexadecimal value 0xE000, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uFFFD', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uFFFD'' character, hexadecimal value 0xFFFD, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('pair', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uD83D\uDE00'' character, hexadecimal value 0x1F600, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Verify();
    end;

    [Test]
    procedure SetAttrName_Disallowed_DocWriteToText()
    begin
        Observer.Observe('u0001', Helper.Cell(9, 1, 1));
        Observer.Observe('u0008', Helper.Cell(9, 8, 1));
        Observer.Observe('u000B', Helper.Cell(9, 11, 1));
        Observer.Observe('u000C', Helper.Cell(9, 12, 1));
        Observer.Observe('u001F', Helper.Cell(9, 31, 1));
        Observer.Observe('uFFFE', Helper.Cell(9, 65534, 1));
        Observer.Observe('uFFFF', Helper.Cell(9, 65535, 1));
        Observer.Observe('uD800', Helper.Cell(9, 55296, 1));
        Observer.Observe('uDC00', Helper.Cell(9, 56320, 1));
        Observer.Expect('u0001', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u0008', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0008'' character, hexadecimal value 0x08, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u000B', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u000B'' character, hexadecimal value 0x0B, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u000C', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u000C'' character, hexadecimal value 0x0C, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u001F', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u001F'' character, hexadecimal value 0x1F, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uFFFE', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uFFFE'' character, hexadecimal value 0xFFFE, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uFFFF', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uFFFF'' character, hexadecimal value 0xFFFF, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uD800', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uD800y'' character, hexadecimal value 0xFFFF2479, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uDC00', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uDC00'' character, hexadecimal value 0xDC00, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Verify();
    end;

    [Test]
    procedure SetAttrName_Allowed_DocWriteToText()
    begin
        Observer.Observe('u0009', Helper.Cell(9, 9, 1));
        Observer.Observe('u000A', Helper.Cell(9, 10, 1));
        Observer.Observe('u000D', Helper.Cell(9, 13, 1));
        Observer.Observe('u007F', Helper.Cell(9, 127, 1));
        Observer.Observe('u0085', Helper.Cell(9, 133, 1));
        Observer.Observe('uD7FF', Helper.Cell(9, 55295, 1));
        Observer.Observe('uE000', Helper.Cell(9, 57344, 1));
        Observer.Observe('uFFFD', Helper.Cell(9, 65533, 1));
        Observer.Observe('pair', Helper.Cell(9, -1, 1));
        Observer.Expect('u0009', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u000A', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\'' character, hexadecimal value 0x0A, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u000D', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u000D'' character, hexadecimal value 0x0D, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u007F', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u007F'' character, hexadecimal value 0x7F, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u0085', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0085'' character, hexadecimal value 0x85, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uD7FF', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uD7FF'' character, hexadecimal value 0xD7FF, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uE000', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uE000'' character, hexadecimal value 0xE000, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uFFFD', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uFFFD'' character, hexadecimal value 0xFFFD, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('pair', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uD83D\uDE00'' character, hexadecimal value 0x1F600, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Verify();
    end;

    [Test]
    procedure AttrName_Disallowed_DocWriteToText()
    begin
        Observer.Observe('u0001', Helper.Cell(10, 1, 1));
        Observer.Observe('u0008', Helper.Cell(10, 8, 1));
        Observer.Observe('u000B', Helper.Cell(10, 11, 1));
        Observer.Observe('u000C', Helper.Cell(10, 12, 1));
        Observer.Observe('u001F', Helper.Cell(10, 31, 1));
        Observer.Observe('uFFFE', Helper.Cell(10, 65534, 1));
        Observer.Observe('uFFFF', Helper.Cell(10, 65535, 1));
        Observer.Observe('uD800', Helper.Cell(10, 55296, 1));
        Observer.Observe('uDC00', Helper.Cell(10, 56320, 1));
        Observer.Expect('u0001', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u0008', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0008'' character, hexadecimal value 0x08, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u000B', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u000B'' character, hexadecimal value 0x0B, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u000C', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u000C'' character, hexadecimal value 0x0C, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u001F', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u001F'' character, hexadecimal value 0x1F, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uFFFE', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uFFFE'' character, hexadecimal value 0xFFFE, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uFFFF', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uFFFF'' character, hexadecimal value 0xFFFF, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uD800', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uD800y'' character, hexadecimal value 0xFFFF2479, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uDC00', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uDC00'' character, hexadecimal value 0xDC00, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Verify();
    end;

    [Test]
    procedure AttrName_Allowed_DocWriteToText()
    begin
        Observer.Observe('u0009', Helper.Cell(10, 9, 1));
        Observer.Observe('u000A', Helper.Cell(10, 10, 1));
        Observer.Observe('u000D', Helper.Cell(10, 13, 1));
        Observer.Observe('u007F', Helper.Cell(10, 127, 1));
        Observer.Observe('u0085', Helper.Cell(10, 133, 1));
        Observer.Observe('uD7FF', Helper.Cell(10, 55295, 1));
        Observer.Observe('uE000', Helper.Cell(10, 57344, 1));
        Observer.Observe('uFFFD', Helper.Cell(10, 65533, 1));
        Observer.Observe('pair', Helper.Cell(10, -1, 1));
        Observer.Expect('u0009', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u000A', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\'' character, hexadecimal value 0x0A, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u000D', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u000D'' character, hexadecimal value 0x0D, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u007F', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u007F'' character, hexadecimal value 0x7F, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u0085', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0085'' character, hexadecimal value 0x85, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uD7FF', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uD7FF'' character, hexadecimal value 0xD7FF, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uE000', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uE000'' character, hexadecimal value 0xE000, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uFFFD', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uFFFD'' character, hexadecimal value 0xFFFD, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('pair', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uD83D\uDE00'' character, hexadecimal value 0x1F600, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Verify();
    end;

    [Test]
    procedure PITarget_Disallowed_DocWriteToText()
    begin
        Observer.Observe('u0001', Helper.Cell(11, 1, 1));
        Observer.Observe('u0008', Helper.Cell(11, 8, 1));
        Observer.Observe('u000B', Helper.Cell(11, 11, 1));
        Observer.Observe('u000C', Helper.Cell(11, 12, 1));
        Observer.Observe('u001F', Helper.Cell(11, 31, 1));
        Observer.Observe('uFFFE', Helper.Cell(11, 65534, 1));
        Observer.Observe('uFFFF', Helper.Cell(11, 65535, 1));
        Observer.Observe('uD800', Helper.Cell(11, 55296, 1));
        Observer.Observe('uDC00', Helper.Cell(11, 56320, 1));
        Observer.Expect('u0001', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u0008', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0008'' character, hexadecimal value 0x08, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u000B', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u000B'' character, hexadecimal value 0x0B, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u000C', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u000C'' character, hexadecimal value 0x0C, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u001F', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u001F'' character, hexadecimal value 0x1F, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uFFFE', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uFFFE'' character, hexadecimal value 0xFFFE, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uFFFF', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uFFFF'' character, hexadecimal value 0xFFFF, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uD800', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uD800y'' character, hexadecimal value 0xFFFF2479, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uDC00', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uDC00'' character, hexadecimal value 0xDC00, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Verify();
    end;

    [Test]
    procedure PITarget_Allowed_DocWriteToText()
    begin
        Observer.Observe('u0009', Helper.Cell(11, 9, 1));
        Observer.Observe('u000A', Helper.Cell(11, 10, 1));
        Observer.Observe('u000D', Helper.Cell(11, 13, 1));
        Observer.Observe('u007F', Helper.Cell(11, 127, 1));
        Observer.Observe('u0085', Helper.Cell(11, 133, 1));
        Observer.Observe('uD7FF', Helper.Cell(11, 55295, 1));
        Observer.Observe('uE000', Helper.Cell(11, 57344, 1));
        Observer.Observe('uFFFD', Helper.Cell(11, 65533, 1));
        Observer.Observe('pair', Helper.Cell(11, -1, 1));
        Observer.Expect('u0009', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0009'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u000A', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\'' character, hexadecimal value 0x0A, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u000D', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u000D'' character, hexadecimal value 0x0D, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u007F', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u007F'' character, hexadecimal value 0x7F, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('u0085', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0085'' character, hexadecimal value 0x85, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uD7FF', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uD7FF'' character, hexadecimal value 0xD7FF, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uE000', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uE000'' character, hexadecimal value 0xE000, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('uFFFD', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uFFFD'' character, hexadecimal value 0xFFFD, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('pair', 'build1 code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\uD83D\uDE00'' character, hexadecimal value 0x1F600, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Verify();
    end;

    [Test]
    procedure NamespaceUri_Disallowed_DocWriteToText()
    begin
        Observer.Observe('u0001', Helper.Cell(12, 1, 1));
        Observer.Observe('u0008', Helper.Cell(12, 8, 1));
        Observer.Observe('u000B', Helper.Cell(12, 11, 1));
        Observer.Observe('u000C', Helper.Cell(12, 12, 1));
        Observer.Observe('u001F', Helper.Cell(12, 31, 1));
        Observer.Observe('uFFFE', Helper.Cell(12, 65534, 1));
        Observer.Observe('uFFFF', Helper.Cell(12, 65535, 1));
        Observer.Observe('uD800', Helper.Cell(12, 55296, 1));
        Observer.Observe('uDC00', Helper.Cell(12, 56320, 1));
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
    procedure NamespaceUri_Allowed_DocWriteToText()
    begin
        Observer.Observe('u0009', Helper.Cell(12, 9, 1));
        Observer.Observe('u000A', Helper.Cell(12, 10, 1));
        Observer.Observe('u000D', Helper.Cell(12, 13, 1));
        Observer.Observe('u007F', Helper.Cell(12, 127, 1));
        Observer.Observe('u0085', Helper.Cell(12, 133, 1));
        Observer.Observe('uD7FF', Helper.Cell(12, 55295, 1));
        Observer.Observe('uE000', Helper.Cell(12, 57344, 1));
        Observer.Observe('uFFFD', Helper.Cell(12, 65533, 1));
        Observer.Observe('pair', Helper.Cell(12, -1, 1));
        Observer.Expect('u0009', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a xmlns="x&#x9;y" />');
        Observer.Expect('u000A', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a xmlns="x&#xA;y" />');
        Observer.Expect('u000D', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a xmlns="x&#xD;y" />');
        Observer.Expect('u007F', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a xmlns="x\u007Fy" />');
        Observer.Expect('u0085', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a xmlns="x\u0085y" />');
        Observer.Expect('uD7FF', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a xmlns="x\uD7FFy" />');
        Observer.Expect('uE000', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a xmlns="x\uE000y" />');
        Observer.Expect('uFFFD', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a xmlns="x\uFFFDy" />');
        Observer.Expect('pair', 'ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a xmlns="x\uD83D\uDE00y" />');
        Observer.Verify();
    end;
}
