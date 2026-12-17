// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnode/xmlnode-writeto-outstream-method
//   and the WriteTo(OutStream) methods of XmlElement and XmlDocument
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"; codeunit 77589 "XML StreamState Bytes" (XmlStreamBytes.al);
//   codeunit 77592 "XML StreamState Kinds More" (XmlWriteToStreamKindsMore.al).
// Probe (al-runner issue 10109, review of the runner change for 10094), written against BC 29.0, 28.5 and 27.5:
//   - 77596: WriteTo of the forms 41-76 of "XML StreamState Kinds More" (an XmlNode of a document with a utf-8 or iso-8859-1
//     declaration or a processing instruction first; U+0001 outside the processing instruction of a document that starts with one;
//     U+0001 in a processing instruction two or three levels down or after a text sibling; U+0001 in attribute places: a namespaced
//     element, an attribute in a namespace, the second attribute of a child, a level-2 element, a child in a declared document, after a
//     text sibling, the root of a declared document, a namespaced root, an attribute added with Add), each into a fresh stream and into
//     a stream that holds WriteText('abc'), with U+0001 and with a valid payload.
//   Facts: every place raises NavNCLArgumentException (code Argument) , at any depth, after a text sibling, in a namespaced element or
//   attribute, and outside the processing instruction of a document that starts with one. It drops the whole value that holds U+0001
//   (an attribute value, text, comment, CDATA or PI data: the bytes of its valid start are not written) and keeps what came before it;
//   a document with a declaration keeps only its declaration line. An XmlNode of a document with a declaration writes standalone="" and,
//   like the direct document, writes its body at the end of the stream and leaves the position at that old end; an XmlNode of a
//   document that starts with a processing instruction behaves as that document.
// BC versions: 27, 28, 29
codeunit 77596 "XML WriteTo Bad Char Places"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Bytes: Codeunit "XML StreamState Bytes";
        More: Codeunit "XML StreamState Kinds More";

    // Like the Cell of "XML WriteTo Receivers" (77586): (1) a fresh Temp Blob stream, WriteTo with U+0001 in the payload, then
    // WriteText('z'), then a valid WriteTo into the same stream; (2) a valid WriteTo into a new stream; (3) a stream holding
    // WriteText('abc'), WriteTo with U+0001, then WriteText('z'); (4) a stream holding WriteText('abc'), a valid WriteTo, WriteText('z').
    local procedure Cell(Name: Text; Form: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        Fresh: Codeunit "Temp Blob";
        PrefBad: Codeunit "Temp Blob";
        PrefOk: Codeunit "Temp Blob";
        OutS: OutStream;
        FreshOutS: OutStream;
        PrefBadS: OutStream;
        PrefOkS: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        if More.TryWrite(Form, More.Bad(), OutS) then
            S := 'ok'
        else
            S := 'E[' + GetLastErrorText() + '|' + GetLastErrorCode() + ']';
        ClearLastError();
        S += ' after=' + Format(TempBlob.Length());
        OutS.WriteText('z');
        S += ' z=' + Format(TempBlob.Length());
        if More.TryWrite(Form, 'xoky', OutS) then
            S += ' valid=' + Format(TempBlob.Length())
        else
            S += ' valid E[' + GetLastErrorCode() + ']';
        ClearLastError();
        Observer.Observe(Name, S);
        Observer.Observe(Name + ' bytes', Bytes.Dump(TempBlob));

        Fresh.CreateOutStream(FreshOutS);
        if More.TryWrite(Form, 'xoky', FreshOutS) then
            Observer.Observe(Name + ' fresh', Bytes.Dump(Fresh))
        else
            Observer.Observe(Name + ' fresh', 'E[' + GetLastErrorCode() + ']');
        ClearLastError();

        PrefBad.CreateOutStream(PrefBadS);
        PrefBadS.WriteText('abc');
        if More.TryWrite(Form, More.Bad(), PrefBadS) then
            S := 'ok'
        else
            S := 'E[' + GetLastErrorCode() + ']';
        ClearLastError();
        S += ' after=' + Format(PrefBad.Length());
        PrefBadS.WriteText('z');
        S += ' z=' + Format(PrefBad.Length());
        Observer.Observe(Name + ' prefix bad', S + ' ' + Bytes.Dump(PrefBad));

        PrefOk.CreateOutStream(PrefOkS);
        PrefOkS.WriteText('abc');
        if More.TryWrite(Form, 'xoky', PrefOkS) then
            S := 'ok'
        else
            S := 'E[' + GetLastErrorCode() + ']';
        ClearLastError();
        S += ' after=' + Format(PrefOk.Length());
        PrefOkS.WriteText('z');
        S += ' z=' + Format(PrefOk.Length());
        Observer.Observe(Name + ' prefix valid', S + ' ' + Bytes.Dump(PrefOk));
    end;

    [Test]
    procedure Utf8DocNode_And_Latin1DocNode()
    begin
        Cell('utf8docnode', 41);
        Cell('latin1docnode', 42);
        Observer.Expect('utf8docnode', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=57 z=58 valid=149');
        Observer.Expect('utf8docnode bytes', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('utf8docnode fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('utf8docnode prefix bad', 'E[Argument] after=57 z=58 6162633C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A');
        Observer.Expect('utf8docnode prefix valid', 'ok after=94 z=94 6162633C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('latin1docnode', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=59 z=60 valid=156');
        Observer.Expect('latin1docnode bytes', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('latin1docnode fresh', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('latin1docnode prefix bad', 'E[Argument] after=62 z=63 6162633C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A');
        Observer.Expect('latin1docnode prefix valid', 'ok after=99 z=99 6162633C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDocNode_And_PiFirstDoc_RootAttr()
    begin
        Cell('pifirstdocnode', 43);
        Cell('pifirstdoc rootattr', 51);
        Observer.Expect('pifirstdocnode', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=48 z=48 valid=59');
        Observer.Expect('pifirstdocnode bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920786F6B793F3E0D0A3C61202F3E');
        Observer.Expect('pifirstdocnode fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920786F6B793F3E0D0A3C61202F3E');
        Observer.Expect('pifirstdocnode prefix bad', 'E[Argument] after=48 z=48 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pifirstdocnode prefix valid', 'ok after=61 z=61 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920786F6B793F3E0D0A3C61202F3E');
        Observer.Expect('pifirstdoc rootattr', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=60 z=60 valid=66');
        Observer.Expect('pifirstdoc rootattr bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C6120783D22786F6B7922202F3E');
        Observer.Expect('pifirstdoc rootattr fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C6120783D22786F6B7922202F3E');
        Observer.Expect('pifirstdoc rootattr prefix bad', 'E[Argument] after=60 z=60 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C6120783D22');
        Observer.Expect('pifirstdoc rootattr prefix valid', 'ok after=68 z=68 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C6120783D22786F6B7922202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_RootText_And_PiFirstDoc_ChildAttr()
    begin
        Cell('pifirstdoc roottext', 52);
        Cell('pifirstdoc childattr', 53);
        Observer.Expect('pifirstdoc roottext', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=57 z=57 valid=63');
        Observer.Expect('pifirstdoc roottext bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E786F6B793C2F613E');
        Observer.Expect('pifirstdoc roottext fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E786F6B793C2F613E');
        Observer.Expect('pifirstdoc roottext prefix bad', 'E[Argument] after=57 z=57 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E');
        Observer.Expect('pifirstdoc roottext prefix valid', 'ok after=65 z=65 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E786F6B793C2F613E');
        Observer.Expect('pifirstdoc childattr', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=80 z=80 valid=92');
        Observer.Expect('pifirstdoc childattr bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Expect('pifirstdoc childattr fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Expect('pifirstdoc childattr prefix bad', 'E[Argument] after=80 z=80 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22');
        Observer.Expect('pifirstdoc childattr prefix valid', 'ok after=94 z=94 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_Comment_And_PiFirstDoc_ChildText()
    begin
        Cell('pifirstdoc comment', 54);
        Cell('pifirstdoc childtext', 55);
        Observer.Expect('pifirstdoc comment', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=78 z=78 valid=89');
        Observer.Expect('pifirstdoc comment bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C212D2D786F6B792D2D3E0D0A3C2F613E');
        Observer.Expect('pifirstdoc comment fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C212D2D786F6B792D2D3E0D0A3C2F613E');
        Observer.Expect('pifirstdoc comment prefix bad', 'E[Argument] after=78 z=78 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C212D2D');
        Observer.Expect('pifirstdoc comment prefix valid', 'ok after=91 z=91 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C212D2D786F6B792D2D3E0D0A3C2F613E');
        Observer.Expect('pifirstdoc childtext', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=77 z=77 valid=89');
        Observer.Expect('pifirstdoc childtext bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('pifirstdoc childtext fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('pifirstdoc childtext prefix bad', 'E[Argument] after=77 z=77 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('pifirstdoc childtext prefix valid', 'ok after=91 z=91 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_CData_And_PiFirstDoc_PiAfterRoot()
    begin
        Cell('pifirstdoc cdata', 56);
        Cell('pifirstdoc piafterroot', 57);
        Observer.Expect('pifirstdoc cdata', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=79 z=79 valid=88');
        Observer.Expect('pifirstdoc cdata bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E3C215B43444154415B786F6B795D5D3E3C2F613E');
        Observer.Expect('pifirstdoc cdata fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E3C215B43444154415B786F6B795D5D3E3C2F613E');
        Observer.Expect('pifirstdoc cdata prefix bad', 'E[Argument] after=79 z=79 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E3C215B43444154415B');
        Observer.Expect('pifirstdoc cdata prefix valid', 'ok after=90 z=90 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E3C215B43444154415B786F6B795D5D3E3C2F613E');
        Observer.Expect('pifirstdoc piafterroot', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=66 z=66 valid=70');
        Observer.Expect('pifirstdoc piafterroot bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C61202F3E0D0A3C3F706920786F6B793F3E');
        Observer.Expect('pifirstdoc piafterroot fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C61202F3E0D0A3C3F706920786F6B793F3E');
        Observer.Expect('pifirstdoc piafterroot prefix bad', 'E[Argument] after=66 z=66 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C61202F3E0D0A3C3F706920');
        Observer.Expect('pifirstdoc piafterroot prefix valid', 'ok after=72 z=72 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C61202F3E0D0A3C3F706920786F6B793F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_PiInRoot_And_PiFirstDoc_RootAttr_Node()
    begin
        Cell('pifirstdoc piinroot', 58);
        Cell('pifirstdoc rootattr node', 59);
        Observer.Expect('pifirstdoc piinroot', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=79 z=79 valid=89');
        Observer.Expect('pifirstdoc piinroot bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C3F706920786F6B793F3E0D0A3C2F613E');
        Observer.Expect('pifirstdoc piinroot fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C3F706920786F6B793F3E0D0A3C2F613E');
        Observer.Expect('pifirstdoc piinroot prefix bad', 'E[Argument] after=79 z=79 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C3F706920');
        Observer.Expect('pifirstdoc piinroot prefix valid', 'ok after=91 z=91 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C3F706920786F6B793F3E0D0A3C2F613E');
        Observer.Expect('pifirstdoc rootattr node', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=60 z=60 valid=66');
        Observer.Expect('pifirstdoc rootattr node bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C6120783D22786F6B7922202F3E');
        Observer.Expect('pifirstdoc rootattr node fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C6120783D22786F6B7922202F3E');
        Observer.Expect('pifirstdoc rootattr node prefix bad', 'E[Argument] after=60 z=60 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C6120783D22');
        Observer.Expect('pifirstdoc rootattr node prefix valid', 'ok after=68 z=68 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C6120783D22786F6B7922202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PiLevel2_And_PiLevel2_Node()
    begin
        Cell('pilevel2', 60);
        Cell('pilevel2 node', 61);
        Observer.Expect('pilevel2', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=24 z=24 valid=42');
        Observer.Expect('pilevel2 bytes', '7A3C613E0D0A20203C623E0D0A202020203C3F706920786F6B793F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('pilevel2 fresh', 'EFBBBF3C613E0D0A20203C623E0D0A202020203C3F706920786F6B793F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('pilevel2 prefix bad', 'E[Argument] after=24 z=24 6162637A613E0D0A20203C623E0D0A202020203C3F706920');
        Observer.Expect('pilevel2 prefix valid', 'ok after=44 z=44 6162637A613E0D0A20203C623E0D0A202020203C3F706920786F6B793F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('pilevel2 node', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=24 z=24 valid=42');
        Observer.Expect('pilevel2 node bytes', '7A3C613E0D0A20203C623E0D0A202020203C3F706920786F6B793F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('pilevel2 node fresh', 'EFBBBF3C613E0D0A20203C623E0D0A202020203C3F706920786F6B793F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('pilevel2 node prefix bad', 'E[Argument] after=24 z=24 6162637A613E0D0A20203C623E0D0A202020203C3F706920');
        Observer.Expect('pilevel2 node prefix valid', 'ok after=44 z=44 6162637A613E0D0A20203C623E0D0A202020203C3F706920786F6B793F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure PiLevel2_InDocument_And_PiLevel3()
    begin
        Cell('pilevel2 indocument', 62);
        Cell('pilevel3', 63);
        Observer.Expect('pilevel2 indocument', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=64 z=64 valid=82');
        Observer.Expect('pilevel2 indocument bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E0D0A202020203C3F706920786F6B793F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('pilevel2 indocument fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E0D0A202020203C3F706920786F6B793F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('pilevel2 indocument prefix bad', 'E[Argument] after=64 z=64 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E0D0A202020203C3F706920');
        Observer.Expect('pilevel2 indocument prefix valid', 'ok after=84 z=84 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E0D0A202020203C3F706920786F6B793F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('pilevel3', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=35 z=35 valid=63');
        Observer.Expect('pilevel3 bytes', '7A3C613E0D0A20203C623E0D0A202020203C633E0D0A2020202020203C3F706920786F6B793F3E0D0A202020203C2F633E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('pilevel3 fresh', 'EFBBBF3C613E0D0A20203C623E0D0A202020203C633E0D0A2020202020203C3F706920786F6B793F3E0D0A202020203C2F633E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('pilevel3 prefix bad', 'E[Argument] after=35 z=35 6162637A613E0D0A20203C623E0D0A202020203C633E0D0A2020202020203C3F706920');
        Observer.Expect('pilevel3 prefix valid', 'ok after=65 z=65 6162637A613E0D0A20203C623E0D0A202020203C633E0D0A2020202020203C3F706920786F6B793F3E0D0A202020203C2F633E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure PiAfterTextSibling_And_PiLevel2_AfterElement()
    begin
        Cell('piaftertextsibling', 64);
        Cell('pilevel2 afterelement', 65);
        Observer.Expect('piaftertextsibling', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=12 z=12 valid=20');
        Observer.Expect('piaftertextsibling bytes', '7A3C613E743C3F706920786F6B793F3E3C2F613E');
        Observer.Expect('piaftertextsibling fresh', 'EFBBBF3C613E743C3F706920786F6B793F3E3C2F613E');
        Observer.Expect('piaftertextsibling prefix bad', 'E[Argument] after=12 z=12 6162637A613E743C3F706920');
        Observer.Expect('piaftertextsibling prefix valid', 'ok after=22 z=22 6162637A613E743C3F706920786F6B793F3E3C2F613E');
        Observer.Expect('pilevel2 afterelement', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=39 z=39 valid=57');
        Observer.Expect('pilevel2 afterelement bytes', '7A3C613E0D0A20203C623E0D0A202020203C633E6F6B3C2F633E0D0A202020203C3F706920786F6B793F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('pilevel2 afterelement fresh', 'EFBBBF3C613E0D0A20203C623E0D0A202020203C633E6F6B3C2F633E0D0A202020203C3F706920786F6B793F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('pilevel2 afterelement prefix bad', 'E[Argument] after=39 z=39 6162637A613E0D0A20203C623E0D0A202020203C633E6F6B3C2F633E0D0A202020203C3F706920');
        Observer.Expect('pilevel2 afterelement prefix valid', 'ok after=59 z=59 6162637A613E0D0A20203C623E0D0A202020203C633E6F6B3C2F633E0D0A202020203C3F706920786F6B793F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_PiLevel2_And_Attr_NamespacedChild()
    begin
        Cell('pifirstdoc pilevel2', 66);
        Cell('attr namespacedchild', 67);
        Observer.Expect('pifirstdoc pilevel2', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=75 z=75 valid=93');
        Observer.Expect('pifirstdoc pilevel2 bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E0D0A202020203C3F706920786F6B793F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('pifirstdoc pilevel2 fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E0D0A202020203C3F706920786F6B793F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('pifirstdoc pilevel2 prefix bad', 'E[Argument] after=75 z=75 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E0D0A202020203C3F706920');
        Observer.Expect('pifirstdoc pilevel2 prefix valid', 'ok after=95 z=95 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6B3F3E0D0A3C613E0D0A20203C623E0D0A202020203C3F706920786F6B793F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('attr namespacedchild', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=29 z=29 valid=55');
        Observer.Expect('attr namespacedchild bytes', '7A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B792220786D6C6E733D2275726E3A7822202F3E0D0A3C2F613E');
        Observer.Expect('attr namespacedchild fresh', 'EFBBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B792220786D6C6E733D2275726E3A7822202F3E0D0A3C2F613E');
        Observer.Expect('attr namespacedchild prefix bad', 'E[Argument] after=29 z=29 6162637A613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22');
        Observer.Expect('attr namespacedchild prefix valid', 'ok after=57 z=57 6162637A613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B792220786D6C6E733D2275726E3A7822202F3E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Attr_InNamespace_And_Attr_ChildSecond()
    begin
        Cell('attr innamespace', 68);
        Cell('attr childsecond', 69);
        Observer.Expect('attr innamespace', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=32 z=32 valid=61');
        Observer.Expect('attr innamespace bytes', '7A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C632070323A783D22786F6B792220786D6C6E733A70323D2275726E3A7922202F3E0D0A3C2F613E');
        Observer.Expect('attr innamespace fresh', 'EFBBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C632070323A783D22786F6B792220786D6C6E733A70323D2275726E3A7922202F3E0D0A3C2F613E');
        Observer.Expect('attr innamespace prefix bad', 'E[Argument] after=32 z=32 6162637A613E0D0A20203C623E6F6B3C2F623E0D0A20203C632070323A783D22');
        Observer.Expect('attr innamespace prefix valid', 'ok after=63 z=63 6162637A613E0D0A20203C623E6F6B3C2F623E0D0A20203C632070323A783D22786F6B792220786D6C6E733A70323D2275726E3A7922202F3E0D0A3C2F613E');
        Observer.Expect('attr childsecond', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=22 z=22 valid=34');
        Observer.Expect('attr childsecond bytes', '7A3C613E0D0A20203C6320783D22312220793D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Expect('attr childsecond fresh', 'EFBBBF3C613E0D0A20203C6320783D22312220793D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Expect('attr childsecond prefix bad', 'E[Argument] after=22 z=22 6162637A613E0D0A20203C6320783D22312220793D22');
        Observer.Expect('attr childsecond prefix valid', 'ok after=36 z=36 6162637A613E0D0A20203C6320783D22312220793D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Attr_Level2_And_Attr_Child_Utf8Doc()
    begin
        Cell('attr level2', 70);
        Cell('attr child utf8doc', 71);
        Observer.Expect('attr level2', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=25 z=25 valid=45');
        Observer.Expect('attr level2 bytes', '7A3C613E0D0A20203C623E0D0A202020203C6320783D22786F6B7922202F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('attr level2 fresh', 'EFBBBF3C613E0D0A20203C623E0D0A202020203C6320783D22786F6B7922202F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('attr level2 prefix bad', 'E[Argument] after=25 z=25 6162637A613E0D0A20203C623E0D0A202020203C6320783D22');
        Observer.Expect('attr level2 prefix valid', 'ok after=47 z=47 6162637A613E0D0A20203C623E0D0A202020203C6320783D22786F6B7922202F3E0D0A20203C2F623E0D0A3C2F613E');
        Observer.Expect('attr child utf8doc', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=57 z=58 valid=152');
        Observer.Expect('attr child utf8doc bytes', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Expect('attr child utf8doc fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Expect('attr child utf8doc prefix bad', 'E[Argument] after=57 z=58 6162633C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A');
        Observer.Expect('attr child utf8doc prefix valid', 'ok after=97 z=97 6162633C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Attr_Child_Latin1Doc_And_Attr_AfterTextSibling()
    begin
        Cell('attr child latin1doc', 72);
        Cell('attr aftertextsibling', 73);
        Observer.Expect('attr child latin1doc', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=59 z=60 valid=159');
        Observer.Expect('attr child latin1doc bytes', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Expect('attr child latin1doc fresh', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Expect('attr child latin1doc prefix bad', 'E[Argument] after=62 z=63 6162633C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A');
        Observer.Expect('attr child latin1doc prefix valid', 'ok after=102 z=102 6162633C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Expect('attr aftertextsibling', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=13 z=13 valid=23');
        Observer.Expect('attr aftertextsibling bytes', '7A3C613E743C6320783D22786F6B7922202F3E3C2F613E');
        Observer.Expect('attr aftertextsibling fresh', 'EFBBBF3C613E743C6320783D22786F6B7922202F3E3C2F613E');
        Observer.Expect('attr aftertextsibling prefix bad', 'E[Argument] after=13 z=13 6162637A613E743C6320783D22');
        Observer.Expect('attr aftertextsibling prefix valid', 'ok after=25 z=25 6162637A613E743C6320783D22786F6B7922202F3E3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Attr_Root_Utf8Doc_And_Attr_NamespacedRoot()
    begin
        Cell('attr root utf8doc', 74);
        Cell('attr namespacedroot', 75);
        Observer.Expect('attr root utf8doc', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=57 z=58 valid=126');
        Observer.Expect('attr root utf8doc bytes', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C6120783D22786F6B7922202F3E');
        Observer.Expect('attr root utf8doc fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C6120783D22786F6B7922202F3E');
        Observer.Expect('attr root utf8doc prefix bad', 'E[Argument] after=57 z=58 6162633C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A');
        Observer.Expect('attr root utf8doc prefix valid', 'ok after=71 z=71 6162633C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A6120783D22786F6B7922202F3E');
        Observer.Expect('attr namespacedroot', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=9 z=9 valid=29');
        Observer.Expect('attr namespacedroot bytes', '7A3C6120783D22786F6B792220786D6C6E733D2275726E3A7822202F3E');
        Observer.Expect('attr namespacedroot fresh', 'EFBBBF3C6120783D22786F6B792220786D6C6E733D2275726E3A7822202F3E');
        Observer.Expect('attr namespacedroot prefix bad', 'E[Argument] after=9 z=9 6162637A6120783D22');
        Observer.Expect('attr namespacedroot prefix valid', 'ok after=31 z=31 6162637A6120783D22786F6B792220786D6C6E733D2275726E3A7822202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Attr_AddedXmlAttribute()
    begin
        Cell('attr addedxmlattribute', 76);
        Observer.Expect('attr addedxmlattribute', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=29 z=29 valid=41');
        Observer.Expect('attr addedxmlattribute bytes', '7A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Expect('attr addedxmlattribute fresh', 'EFBBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Expect('attr addedxmlattribute prefix bad', 'E[Argument] after=29 z=29 6162637A613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22');
        Observer.Expect('attr addedxmlattribute prefix valid', 'ok after=43 z=43 6162637A613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Verify();
    end;
}
