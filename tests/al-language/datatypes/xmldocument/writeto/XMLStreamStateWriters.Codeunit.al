// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-outstream-method
//   and the WriteTo(OutStream) methods of XmlElement, XmlNode, XmlText, XmlComment, XmlCData, XmlProcessingInstruction, XmlAttribute
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"; codeunit 77589 "XML StreamState Bytes" (XmlStreamBytes.al).
// Probe (al-runner issue 10084), written against BC 29.0, 28.5 and 27.5 (same values on all three):
//   - 77583: WriteTo of a value that holds U+0001 into a fresh Temp Blob stream, for every writer form. Records the error, the
//     stream length after it, the bytes after a following WriteText('z') and after a valid WriteTo into the same stream, and the
//     bytes of a valid WriteTo into a new stream. Every form raises NavNCLArgumentException (code Argument); the bytes written
//     before the bad character stay in the stream.
//   - 77584: a valid WriteTo after different prefixes (none, 1, 3, 10 chars, one Byte, U+00E9, Write of a Text, two WriteText).
//     Records the length before, after the WriteTo and after WriteText('z'), and the final bytes.
//   - 77585: the same XML written through each OutStream encoding (default, Windows, MSDos, UTF8, UTF16), into a fresh stream
//     and after 'ab'. Records the final bytes.
//   Facts: WriteTo writes UTF-8 (or the declared iso-8859-1) whatever the OutStream encoding; into an empty stream it starts
//   with the UTF-8 BOM (not for XmlAttribute and not for an iso-8859-1 declaration); a document without a declaration gets
//   one. A WriteText after the WriteTo does not append: it overwrites bytes inside the written XML (the final bytes show where).
// BC versions: 27, 28, 29
// local object: builds one XML receiver around a payload text and writes it to an OutStream (no test codeunit).
// Form: 1 element <a><b>ok</b><c>P</c></a>, 2 a document holding that element, 3 that element as XmlNode, 4 XmlText P, 5 XmlComment P,
// 6 XmlCData P, 7 XmlProcessingInstruction pi P, 8 XmlAttribute x=P, 9 element <a><b>ok</b><c x="P"/></a>, 10 a document holding that
// element, 11 element <a><b>ok</b><!--P--></a>, 12 a document holding that element, 13 XmlText P as XmlNode, 14 a document holding
// <a><b>ok</b><![CDATA[P]]></a>, 15 a document with XmlDeclaration 1.0/utf-8 holding element 1, 16 a document with XmlDeclaration
// 1.0/iso-8859-1 holding element 1.
codeunit 77588 "XML StreamState Writers"
{
    [TryFunction]
    procedure TryWrite(Form: Integer; Payload: Text; var OutS: OutStream)
    begin
        Write(Form, Payload, OutS);
    end;

    procedure Write(Form: Integer; Payload: Text; var OutS: OutStream)
    var
        Doc: XmlDocument;
        Elem: XmlElement;
        Txt: XmlText;
        Com: XmlComment;
        CData: XmlCData;
        PI: XmlProcessingInstruction;
        Attr: XmlAttribute;
    begin
        case Form of
            1:
                Tree(Payload).WriteTo(OutS);
            2:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(Tree(Payload));
                    Doc.WriteTo(OutS);
                end;
            3:
                Tree(Payload).AsXmlNode().WriteTo(OutS);
            4:
                begin
                    Txt := XmlText.Create(Payload);
                    Txt.WriteTo(OutS);
                end;
            5:
                begin
                    Com := XmlComment.Create(Payload);
                    Com.WriteTo(OutS);
                end;
            6:
                begin
                    CData := XmlCData.Create(Payload);
                    CData.WriteTo(OutS);
                end;
            7:
                begin
                    PI := XmlProcessingInstruction.Create('pi', Payload);
                    PI.WriteTo(OutS);
                end;
            8:
                begin
                    Attr := XmlAttribute.Create('x', Payload);
                    Attr.WriteTo(OutS);
                end;
            9:
                AttrTree(Payload).WriteTo(OutS);
            10:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(AttrTree(Payload));
                    Doc.WriteTo(OutS);
                end;
            11:
                CommentTree(Payload).WriteTo(OutS);
            12:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(CommentTree(Payload));
                    Doc.WriteTo(OutS);
                end;
            13:
                begin
                    Txt := XmlText.Create(Payload);
                    Txt.AsXmlNode().WriteTo(OutS);
                end;
            14:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.Add(XmlElement.Create('b', '', 'ok'));
                    Elem.Add(XmlCData.Create(Payload));
                    Doc := XmlDocument.Create();
                    Doc.Add(Elem);
                    Doc.WriteTo(OutS);
                end;
            15, 16:
                begin
                    Doc := XmlDocument.Create();
                    if Form = 15 then
                        Doc.SetDeclaration(XmlDeclaration.Create('1.0', 'utf-8', ''))
                    else
                        Doc.SetDeclaration(XmlDeclaration.Create('1.0', 'iso-8859-1', ''));
                    Doc.Add(Tree(Payload));
                    Doc.WriteTo(OutS);
                end;
        end;
    end;

    local procedure Tree(Payload: Text) Elem: XmlElement
    begin
        Elem := XmlElement.Create('a');
        Elem.Add(XmlElement.Create('b', '', 'ok'));
        Elem.Add(XmlElement.Create('c', '', Payload));
    end;

    local procedure AttrTree(Payload: Text) Elem: XmlElement
    var
        C: XmlElement;
    begin
        Elem := XmlElement.Create('a');
        Elem.Add(XmlElement.Create('b', '', 'ok'));
        C := XmlElement.Create('c');
        C.SetAttribute('x', Payload);
        Elem.Add(C);
    end;

    local procedure CommentTree(Payload: Text) Elem: XmlElement
    begin
        Elem := XmlElement.Create('a');
        Elem.Add(XmlElement.Create('b', '', 'ok'));
        Elem.Add(XmlComment.Create(Payload));
    end;

    procedure Bad(): Text
    var
        C: Text[1];
    begin
        C[1] := 1;
        exit('x' + C + 'y');
    end;
}

codeunit 77583 "XML WriteTo Error Stream"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Bytes: Codeunit "XML StreamState Bytes";
        Writers: Codeunit "XML StreamState Writers";

    // A fresh Temp Blob stream; WriteTo of the form with U+0001 in its payload; then WriteText('z'); then a valid WriteTo of the same form
    // into the same stream; the length after each step and the bytes at the end. Then a valid WriteTo of the form into a new stream.
    local procedure Cell(Name: Text; Form: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        Fresh: Codeunit "Temp Blob";
        OutS: OutStream;
        FreshOutS: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        if Writers.TryWrite(Form, Writers.Bad(), OutS) then
            S := 'ok'
        else
            S := 'E[' + GetLastErrorText() + '|' + GetLastErrorCode() + ']';
        ClearLastError();
        S += ' after=' + Format(TempBlob.Length());
        OutS.WriteText('z');
        S += ' z=' + Format(TempBlob.Length());
        if Writers.TryWrite(Form, 'xoky', OutS) then
            S += ' valid=' + Format(TempBlob.Length())
        else
            S += ' valid E[' + GetLastErrorCode() + ']';
        ClearLastError();
        Observer.Observe(Name, S);
        Observer.Observe(Name + ' bytes', Bytes.Dump(TempBlob));
        Fresh.CreateOutStream(FreshOutS);
        if Writers.TryWrite(Form, 'xoky', FreshOutS) then
            Observer.Observe(Name + ' fresh', Bytes.Dump(Fresh))
        else
            Observer.Observe(Name + ' fresh', 'E[' + GetLastErrorCode() + ']');
        ClearLastError();
    end;

    [Test]
    procedure Element_Document_Node()
    begin
        Cell('element', 1);
        Cell('document', 2);
        Cell('node', 3);
        Observer.Expect('element', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=26 z=26 valid=38');
        Observer.Expect('element bytes', '7A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('element fresh', 'EFBBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('document', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=66 z=66 valid=78');
        Observer.Expect('document bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('document fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('node', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=26 z=26 valid=38');
        Observer.Expect('node bytes', '7A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('node fresh', 'EFBBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Comment_TextNode()
    begin
        Cell('xmltext', 4);
        Cell('comment', 5);
        Cell('textnode', 13);
        Observer.Expect('xmltext', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=3 z=3 valid=5');
        Observer.Expect('xmltext bytes', '7A786F6B79');
        Observer.Expect('xmltext fresh', 'EFBBBF786F6B79');
        Observer.Expect('comment', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=7 z=7 valid=12');
        Observer.Expect('comment bytes', '7A3C212D2D786F6B792D2D3E');
        Observer.Expect('comment fresh', 'EFBBBF3C212D2D786F6B792D2D3E');
        Observer.Expect('textnode', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=3 z=3 valid=5');
        Observer.Expect('textnode bytes', '7A786F6B79');
        Observer.Expect('textnode fresh', 'EFBBBF786F6B79');
        Observer.Verify();
    end;

    [Test]
    procedure CData_PI_Attribute()
    begin
        Cell('cdata', 6);
        Cell('pi', 7);
        Cell('attribute', 8);
        Observer.Expect('cdata', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=12 z=12 valid=17');
        Observer.Expect('cdata bytes', '7A3C215B43444154415B786F6B795D5D3E');
        Observer.Expect('cdata fresh', 'EFBBBF3C215B43444154415B786F6B795D5D3E');
        Observer.Expect('pi', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=8 z=8 valid=12');
        Observer.Expect('pi bytes', '7A3C3F706920786F6B793F3E');
        Observer.Expect('pi fresh', 'EFBBBF3C3F706920786F6B793F3E');
        Observer.Expect('attribute', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=0 z=1 valid=9');
        Observer.Expect('attribute bytes', '7A783D22786F6B7922');
        Observer.Expect('attribute fresh', '783D22786F6B7922');
        Observer.Verify();
    end;

    [Test]
    procedure AttributeValue_InElement_InDocument()
    begin
        Cell('element attr', 9);
        Cell('document attr', 10);
        Observer.Expect('element attr', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=29 z=29 valid=41');
        Observer.Expect('element attr bytes', '7A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Expect('element attr fresh', 'EFBBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Expect('document attr', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=69 z=69 valid=81');
        Observer.Expect('document attr bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Expect('document attr fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C6320783D22786F6B7922202F3E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure CommentChild_InElement_InDocument()
    begin
        Cell('element comment', 11);
        Cell('document comment', 12);
        Observer.Expect('element comment', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=27 z=27 valid=38');
        Observer.Expect('element comment bytes', '7A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C212D2D786F6B792D2D3E0D0A3C2F613E');
        Observer.Expect('element comment fresh', 'EFBBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C212D2D786F6B792D2D3E0D0A3C2F613E');
        Observer.Expect('document comment', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=67 z=67 valid=78');
        Observer.Expect('document comment bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C212D2D786F6B792D2D3E0D0A3C2F613E');
        Observer.Expect('document comment fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C212D2D786F6B792D2D3E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure CDataChild_InDocument()
    begin
        Cell('document cdata', 14);
        Observer.Expect('document cdata', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=68 z=68 valid=77');
        Observer.Expect('document cdata bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E3C215B43444154415B786F6B795D5D3E3C2F613E');
        Observer.Expect('document cdata fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E3C215B43444154415B786F6B795D5D3E3C2F613E');
        Observer.Verify();
    end;
}

codeunit 77584 "XML WriteTo Written Stream"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Bytes: Codeunit "XML StreamState Bytes";
        Writers: Codeunit "XML StreamState Writers";

    // Prefix: 0 nothing, 1 WriteText('a'), 2 WriteText('abc'), 3 WriteText('abcdefghij'), 4 Write of one Byte 65, 5 WriteText of U+00E9,
    // 6 Write('abc') (a Text), 7 WriteText('ab') then WriteText('c'). Then a valid WriteTo of the form, then WriteText('z').
    local procedure Cell(Form: Integer; Prefix: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        B: Byte;
        S: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        case Prefix of
            1:
                OutS.WriteText('a');
            2:
                OutS.WriteText('abc');
            3:
                OutS.WriteText('abcdefghij');
            4:
                begin
                    B := 65;
                    OutS.Write(B);
                end;
            5:
                OutS.WriteText('é');
            6:
                OutS.Write('abc');
            7:
                begin
                    OutS.WriteText('ab');
                    OutS.WriteText('c');
                end;
        end;
        S := 'b=' + Format(TempBlob.Length());
        Writers.Write(Form, 'xoky', OutS);
        S += ' a=' + Format(TempBlob.Length());
        OutS.WriteText('z');
        S += ' z=' + Format(TempBlob.Length()) + ' ' + Bytes.Dump(TempBlob);
        Observer.Observe('prefix ' + Format(Prefix), S);
    end;

    local procedure Run(Form: Integer)
    var
        Prefix: Integer;
    begin
        for Prefix := 0 to 7 do
            Cell(Form, Prefix);
    end;

    [Test]
    procedure XmlText_Prefixes()
    begin
        Run(4);
        Observer.Expect('prefix 0', 'b=0 a=7 z=7 7ABBBF786F6B79');
        Observer.Expect('prefix 1', 'b=1 a=5 z=5 617A6F6B79');
        Observer.Expect('prefix 2', 'b=3 a=7 z=7 6162637A6F6B79');
        Observer.Expect('prefix 3', 'b=10 a=14 z=14 6162636465666768696A7A6F6B79');
        Observer.Expect('prefix 4', 'b=1 a=5 z=5 417A6F6B79');
        Observer.Expect('prefix 5', 'b=1 a=5 z=5 827A6F6B79');
        Observer.Expect('prefix 6', 'b=4 a=8 z=8 616263007A6F6B79');
        Observer.Expect('prefix 7', 'b=3 a=7 z=7 6162637A6F6B79');
        Observer.Verify();
    end;

    [Test]
    procedure XmlComment_Prefixes()
    begin
        Run(5);
        Observer.Expect('prefix 0', 'b=0 a=14 z=14 7ABBBF3C212D2D786F6B792D2D3E');
        Observer.Expect('prefix 1', 'b=1 a=12 z=12 617A212D2D786F6B792D2D3E');
        Observer.Expect('prefix 2', 'b=3 a=14 z=14 6162637A212D2D786F6B792D2D3E');
        Observer.Expect('prefix 3', 'b=10 a=21 z=21 6162636465666768696A7A212D2D786F6B792D2D3E');
        Observer.Expect('prefix 4', 'b=1 a=12 z=12 417A212D2D786F6B792D2D3E');
        Observer.Expect('prefix 5', 'b=1 a=12 z=12 827A212D2D786F6B792D2D3E');
        Observer.Expect('prefix 6', 'b=4 a=15 z=15 616263007A212D2D786F6B792D2D3E');
        Observer.Expect('prefix 7', 'b=3 a=14 z=14 6162637A212D2D786F6B792D2D3E');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCData_Prefixes()
    begin
        Run(6);
        Observer.Expect('prefix 0', 'b=0 a=19 z=19 7ABBBF3C215B43444154415B786F6B795D5D3E');
        Observer.Expect('prefix 1', 'b=1 a=17 z=17 617A215B43444154415B786F6B795D5D3E');
        Observer.Expect('prefix 2', 'b=3 a=19 z=19 6162637A215B43444154415B786F6B795D5D3E');
        Observer.Expect('prefix 3', 'b=10 a=26 z=26 6162636465666768696A7A215B43444154415B786F6B795D5D3E');
        Observer.Expect('prefix 4', 'b=1 a=17 z=17 417A215B43444154415B786F6B795D5D3E');
        Observer.Expect('prefix 5', 'b=1 a=17 z=17 827A215B43444154415B786F6B795D5D3E');
        Observer.Expect('prefix 6', 'b=4 a=20 z=20 616263007A215B43444154415B786F6B795D5D3E');
        Observer.Expect('prefix 7', 'b=3 a=19 z=19 6162637A215B43444154415B786F6B795D5D3E');
        Observer.Verify();
    end;

    [Test]
    procedure XmlProcessingInstruction_Prefixes()
    begin
        Run(7);
        Observer.Expect('prefix 0', 'b=0 a=14 z=14 7ABBBF3C3F706920786F6B793F3E');
        Observer.Expect('prefix 1', 'b=1 a=12 z=12 617A3F706920786F6B793F3E');
        Observer.Expect('prefix 2', 'b=3 a=14 z=14 6162637A3F706920786F6B793F3E');
        Observer.Expect('prefix 3', 'b=10 a=21 z=21 6162636465666768696A7A3F706920786F6B793F3E');
        Observer.Expect('prefix 4', 'b=1 a=12 z=12 417A3F706920786F6B793F3E');
        Observer.Expect('prefix 5', 'b=1 a=12 z=12 827A3F706920786F6B793F3E');
        Observer.Expect('prefix 6', 'b=4 a=15 z=15 616263007A3F706920786F6B793F3E');
        Observer.Expect('prefix 7', 'b=3 a=14 z=14 6162637A3F706920786F6B793F3E');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttribute_Prefixes()
    begin
        Run(8);
        Observer.Expect('prefix 0', 'b=0 a=8 z=9 783D22786F6B79227A');
        Observer.Expect('prefix 1', 'b=1 a=9 z=10 61783D22786F6B79227A');
        Observer.Expect('prefix 2', 'b=3 a=11 z=12 616263783D22786F6B79227A');
        Observer.Expect('prefix 3', 'b=10 a=18 z=19 6162636465666768696A783D22786F6B79227A');
        Observer.Expect('prefix 4', 'b=1 a=9 z=10 41783D22786F6B79227A');
        Observer.Expect('prefix 5', 'b=1 a=9 z=10 82783D22786F6B79227A');
        Observer.Expect('prefix 6', 'b=4 a=12 z=13 61626300783D22786F6B79227A');
        Observer.Expect('prefix 7', 'b=3 a=11 z=12 616263783D22786F6B79227A');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextNode_Prefixes()
    begin
        Run(13);
        Observer.Expect('prefix 0', 'b=0 a=7 z=7 7ABBBF786F6B79');
        Observer.Expect('prefix 1', 'b=1 a=5 z=5 617A6F6B79');
        Observer.Expect('prefix 2', 'b=3 a=7 z=7 6162637A6F6B79');
        Observer.Expect('prefix 3', 'b=10 a=14 z=14 6162636465666768696A7A6F6B79');
        Observer.Expect('prefix 4', 'b=1 a=5 z=5 417A6F6B79');
        Observer.Expect('prefix 5', 'b=1 a=5 z=5 827A6F6B79');
        Observer.Expect('prefix 6', 'b=4 a=8 z=8 616263007A6F6B79');
        Observer.Expect('prefix 7', 'b=3 a=7 z=7 6162637A6F6B79');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Prefixes()
    begin
        Run(1);
        Observer.Expect('prefix 0', 'b=0 a=40 z=40 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 1', 'b=1 a=38 z=38 617A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 2', 'b=3 a=40 z=40 6162637A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 3', 'b=10 a=47 z=47 6162636465666768696A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 4', 'b=1 a=38 z=38 417A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 5', 'b=1 a=38 z=38 827A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 6', 'b=4 a=41 z=41 616263007A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 7', 'b=3 a=40 z=40 6162637A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Node_Prefixes()
    begin
        Run(3);
        Observer.Expect('prefix 0', 'b=0 a=40 z=40 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 1', 'b=1 a=38 z=38 617A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 2', 'b=3 a=40 z=40 6162637A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 3', 'b=10 a=47 z=47 6162636465666768696A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 4', 'b=1 a=38 z=38 417A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 5', 'b=1 a=38 z=38 827A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 6', 'b=4 a=41 z=41 616263007A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 7', 'b=3 a=40 z=40 6162637A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Prefixes()
    begin
        Run(2);
        Observer.Expect('prefix 0', 'b=0 a=80 z=80 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 1', 'b=1 a=78 z=78 617A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 2', 'b=3 a=80 z=80 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 3', 'b=10 a=87 z=87 6162636465666768696A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 4', 'b=1 a=78 z=78 417A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 5', 'b=1 a=78 z=78 827A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 6', 'b=4 a=81 z=81 616263007A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('prefix 7', 'b=3 a=80 z=80 6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;
}

codeunit 77585 "XML WriteTo Encodings"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Bytes: Codeunit "XML StreamState Bytes";
        Writers: Codeunit "XML StreamState Writers";

    // An OutStream per TextEncoding over a new Temp Blob, optionally WriteText('ab') first, then a valid WriteTo of the form with payload
    // x U+00E9, then WriteText('z'); the bytes at the end.
    local procedure Run(Form: Integer; WithPrefix: Boolean)
    var
        Enc: Integer;
    begin
        for Enc := 0 to 4 do
            Cell(Form, Enc, WithPrefix);
    end;

    local procedure Cell(Form: Integer; Enc: Integer; WithPrefix: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Name: Text;
    begin
        case Enc of
            0:
                begin
                    Name := 'default';
                    TempBlob.CreateOutStream(OutS);
                end;
            1:
                begin
                    Name := 'windows';
                    TempBlob.CreateOutStream(OutS, TextEncoding::Windows);
                end;
            2:
                begin
                    Name := 'msdos';
                    TempBlob.CreateOutStream(OutS, TextEncoding::MSDos);
                end;
            3:
                begin
                    Name := 'utf8';
                    TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
                end;
            4:
                begin
                    Name := 'utf16';
                    TempBlob.CreateOutStream(OutS, TextEncoding::UTF16);
                end;
        end;
        if WithPrefix then
            OutS.WriteText('ab');
        Writers.Write(Form, 'xé', OutS);
        OutS.WriteText('z');
        Observer.Observe(Name, Bytes.Dump(TempBlob));
    end;

    [Test]
    procedure Document_Fresh()
    begin
        Run(2, false);
        Observer.Expect('default', '7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('windows', '7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('msdos', '7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('utf8', '7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('utf16', '7A00BF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Written()
    begin
        Run(2, true);
        Observer.Expect('default', '61627A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('windows', '61627A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('msdos', '61627A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('utf8', '61627A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('utf16', '610062007A00786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Fresh()
    begin
        Run(1, false);
        Observer.Expect('default', '7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('windows', '7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('msdos', '7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('utf8', '7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('utf16', '7A00BF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Written()
    begin
        Run(1, true);
        Observer.Expect('default', '61627A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('windows', '61627A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('msdos', '61627A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('utf8', '61627A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('utf16', '610062007A003E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure XmlText_Fresh()
    begin
        Run(4, false);
        Observer.Expect('default', '7ABBBF78C3A9');
        Observer.Expect('windows', '7ABBBF78C3A9');
        Observer.Expect('msdos', '7ABBBF78C3A9');
        Observer.Expect('utf8', '7ABBBF78C3A9');
        Observer.Expect('utf16', '7A00BF78C3A9');
        Observer.Verify();
    end;

    [Test]
    procedure XmlText_Written()
    begin
        Run(4, true);
        Observer.Expect('default', '61627AC3A9');
        Observer.Expect('windows', '61627AC3A9');
        Observer.Expect('msdos', '61627AC3A9');
        Observer.Expect('utf8', '61627AC3A9');
        Observer.Expect('utf16', '610062007A00A9');
        Observer.Verify();
    end;

    [Test]
    procedure DeclarationUtf8_Fresh()
    begin
        Run(15, false);
        Observer.Expect('default', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('windows', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('msdos', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('utf8', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('utf16', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A003E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure DeclarationUtf8_Written()
    begin
        Run(15, true);
        Observer.Expect('default', '61623C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('windows', '61623C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('msdos', '61623C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('utf8', '61623C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Expect('utf16', '610062003C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A003E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78C3A93C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure DeclarationLatin1_Fresh()
    begin
        Run(16, false);
        Observer.Expect('default', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78E93C2F633E0D0A3C2F613E');
        Observer.Expect('windows', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78E93C2F633E0D0A3C2F613E');
        Observer.Expect('msdos', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78E93C2F633E0D0A3C2F613E');
        Observer.Expect('utf8', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78E93C2F633E0D0A3C2F613E');
        Observer.Expect('utf16', '3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A003E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78E93C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure DeclarationLatin1_Written()
    begin
        Run(16, true);
        Observer.Expect('default', '61623C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78E93C2F633E0D0A3C2F613E');
        Observer.Expect('windows', '61623C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78E93C2F633E0D0A3C2F613E');
        Observer.Expect('msdos', '61623C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78E93C2F633E0D0A3C2F613E');
        Observer.Expect('utf8', '61623C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78E93C2F633E0D0A3C2F613E');
        Observer.Expect('utf16', '610062003C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A003E0D0A20203C623E6F6B3C2F623E0D0A20203C633E78E93C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;
}
