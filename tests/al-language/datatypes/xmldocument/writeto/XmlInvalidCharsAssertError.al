// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Xml Invalid Chars Helper (96920)
// Probe: measured on local BC 27.5, 28.5 and 29.0 service tiers (al-runner issue 10199); every literal asserted below is what those tiers produced. The corpus CI matrix checks the same versions.
// Facts: the same errors under asserterror: WriteTo of a document with U+0001 at each value location raises code Argument, text "Exception of type ...NavNCLArgumentException was thrown." and leaves the Text variable unchanged; Create with U+0001 in a name raises code Xml:Xml; every WriteTo path of element text raises Argument.
// BC versions: 27.5, 28.5, 29.0

codeunit 96926 "Xml Invalid Chars AssertError"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "Xml Invalid Chars Helper";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure ElemText_u0001_AssertError_DocWriteTo()
    var
        Doc: XmlDocument;
        Result: Text;
    begin
        Helper.Build(1, 'x' + Helper.Ch(1) + 'y', Doc);
        Result := 'before';
        asserterror Doc.WriteTo(Result);
        Observer.ObserveError('write');
        Observer.Observe('result', Result);
        Observer.Expect('write|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('write|code', 'Argument');
        Observer.Expect('result', 'before');
        Observer.Verify();
    end;

    [Test]
    procedure TextNode_u0001_AssertError_DocWriteTo()
    var
        Doc: XmlDocument;
        Result: Text;
    begin
        Helper.Build(2, 'x' + Helper.Ch(1) + 'y', Doc);
        Result := 'before';
        asserterror Doc.WriteTo(Result);
        Observer.ObserveError('write');
        Observer.Observe('result', Result);
        Observer.Expect('write|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('write|code', 'Argument');
        Observer.Expect('result', 'before');
        Observer.Verify();
    end;

    [Test]
    procedure SetAttrValue_u0001_AssertError_DocWriteTo()
    var
        Doc: XmlDocument;
        Result: Text;
    begin
        Helper.Build(3, 'x' + Helper.Ch(1) + 'y', Doc);
        Result := 'before';
        asserterror Doc.WriteTo(Result);
        Observer.ObserveError('write');
        Observer.Observe('result', Result);
        Observer.Expect('write|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('write|code', 'Argument');
        Observer.Expect('result', 'before');
        Observer.Verify();
    end;

    [Test]
    procedure AttrValue_u0001_AssertError_DocWriteTo()
    var
        Doc: XmlDocument;
        Result: Text;
    begin
        Helper.Build(4, 'x' + Helper.Ch(1) + 'y', Doc);
        Result := 'before';
        asserterror Doc.WriteTo(Result);
        Observer.ObserveError('write');
        Observer.Observe('result', Result);
        Observer.Expect('write|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('write|code', 'Argument');
        Observer.Expect('result', 'before');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_u0001_AssertError_DocWriteTo()
    var
        Doc: XmlDocument;
        Result: Text;
    begin
        Helper.Build(5, 'x' + Helper.Ch(1) + 'y', Doc);
        Result := 'before';
        asserterror Doc.WriteTo(Result);
        Observer.ObserveError('write');
        Observer.Observe('result', Result);
        Observer.Expect('write|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('write|code', 'Argument');
        Observer.Expect('result', 'before');
        Observer.Verify();
    end;

    [Test]
    procedure CData_u0001_AssertError_DocWriteTo()
    var
        Doc: XmlDocument;
        Result: Text;
    begin
        Helper.Build(6, 'x' + Helper.Ch(1) + 'y', Doc);
        Result := 'before';
        asserterror Doc.WriteTo(Result);
        Observer.ObserveError('write');
        Observer.Observe('result', Result);
        Observer.Expect('write|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('write|code', 'Argument');
        Observer.Expect('result', 'before');
        Observer.Verify();
    end;

    [Test]
    procedure PIData_u0001_AssertError_DocWriteTo()
    var
        Doc: XmlDocument;
        Result: Text;
    begin
        Helper.Build(7, 'x' + Helper.Ch(1) + 'y', Doc);
        Result := 'before';
        asserterror Doc.WriteTo(Result);
        Observer.ObserveError('write');
        Observer.Observe('result', Result);
        Observer.Expect('write|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('write|code', 'Argument');
        Observer.Expect('result', 'before');
        Observer.Verify();
    end;

    [Test]
    procedure NamespaceUri_u0001_AssertError_DocWriteTo()
    var
        Doc: XmlDocument;
        Result: Text;
    begin
        Helper.Build(12, 'x' + Helper.Ch(1) + 'y', Doc);
        Result := 'before';
        asserterror Doc.WriteTo(Result);
        Observer.ObserveError('write');
        Observer.Observe('result', Result);
        Observer.Expect('write|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('write|code', 'Argument');
        Observer.Expect('result', 'before');
        Observer.Verify();
    end;

    [Test]
    procedure ElemName_u0001_AssertError_Create()
    var
        Doc: XmlDocument;
    begin
        asserterror Helper.Build(8, 'x' + Helper.Ch(1) + 'y', Doc);
        Observer.ObserveError('create');
        Observer.Expect('create|text', 'The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('create|code', 'Xml:Xml');
        Observer.Verify();
    end;

    [Test]
    procedure SetAttrName_u0001_AssertError_Create()
    var
        Doc: XmlDocument;
    begin
        asserterror Helper.Build(9, 'x' + Helper.Ch(1) + 'y', Doc);
        Observer.ObserveError('create');
        Observer.Expect('create|text', 'The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('create|code', 'Xml:Xml');
        Observer.Verify();
    end;

    [Test]
    procedure AttrName_u0001_AssertError_Create()
    var
        Doc: XmlDocument;
    begin
        asserterror Helper.Build(10, 'x' + Helper.Ch(1) + 'y', Doc);
        Observer.ObserveError('create');
        Observer.Expect('create|text', 'The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('create|code', 'Xml:Xml');
        Observer.Verify();
    end;

    [Test]
    procedure PITarget_u0001_AssertError_Create()
    var
        Doc: XmlDocument;
    begin
        asserterror Helper.Build(11, 'x' + Helper.Ch(1) + 'y', Doc);
        Observer.ObserveError('create');
        Observer.Expect('create|text', 'The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('create|code', 'Xml:Xml');
        Observer.Verify();
    end;

    [Test]
    procedure ElemText_u0001_AssertError_AllPaths()
    var
        Doc: XmlDocument;
        Result: Text;
    begin
        Helper.Build(1, 'x' + Helper.Ch(1) + 'y', Doc);
        Result := '';
        asserterror Helper.Write(1, 1, Doc, Result);
        Observer.ObserveError('DocText');
        Result := '';
        asserterror Helper.Write(2, 1, Doc, Result);
        Observer.ObserveError('DocStream');
        Result := '';
        asserterror Helper.Write(3, 1, Doc, Result);
        Observer.ObserveError('ElemText');
        Result := '';
        asserterror Helper.Write(4, 1, Doc, Result);
        Observer.ObserveError('ElemStream');
        Result := '';
        asserterror Helper.Write(5, 1, Doc, Result);
        Observer.ObserveError('NodeText');
        Result := '';
        asserterror Helper.Write(6, 1, Doc, Result);
        Observer.ObserveError('NodeStream');
        Result := '';
        asserterror Helper.Write(7, 1, Doc, Result);
        Observer.ObserveError('DocOptText');
        Result := '';
        asserterror Helper.Write(8, 1, Doc, Result);
        Observer.ObserveError('DocOptStream');
        Result := '';
        asserterror Helper.Write(9, 1, Doc, Result);
        Observer.ObserveError('ChildNodes');
        Result := '';
        asserterror Helper.Write(11, 1, Doc, Result);
        Observer.ObserveError('TypedText');
        Observer.Expect('DocText|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('DocText|code', 'Argument');
        Observer.Expect('DocStream|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('DocStream|code', 'Argument');
        Observer.Expect('ElemText|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('ElemText|code', 'Argument');
        Observer.Expect('ElemStream|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('ElemStream|code', 'Argument');
        Observer.Expect('NodeText|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('NodeText|code', 'Argument');
        Observer.Expect('NodeStream|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('NodeStream|code', 'Argument');
        Observer.Expect('DocOptText|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('DocOptText|code', 'Argument');
        Observer.Expect('DocOptStream|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('DocOptStream|code', 'Argument');
        Observer.Expect('ChildNodes|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('ChildNodes|code', 'Argument');
        Observer.Expect('TypedText|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('TypedText|code', 'Argument');
        Observer.Verify();
    end;
}
