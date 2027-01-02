// Scope: in-scope
// Fixtures used: codeunit 77590 "XML StreamState Kinds" (XmlWriteToStreamReceivers.al), codeunit 77589 "XML StreamState Bytes"
//   (XmlStreamBytes.al). Helper of XmlWriteToStreamPairs.al, XmlWriteToStreamTriples.al and XmlWriteToStreamPlaces.al
//   (al-runner issues 10094, 10109; review of the runner change for 10094).
// local object: more WriteTo(OutStream) receivers and the sequence runner of the pair and triple probes (no test codeunit).
// Forms 1-36 are those of "XML StreamState Kinds". 41 a document with XmlDeclaration 1.0/utf-8 holding <a><b>ok</b><c>P</c></a>, as
// XmlNode; 42 the same with an iso-8859-1 declaration, as XmlNode; 43 form 31 (processing instruction P before the root <a/>) as XmlNode.
// Every form from 51 on is a document or element with P at one place:
// 51-58 a document whose first child is the processing instruction <?pi ok?>, then the root: 51 <a x="P"/>, 52 <a>P</a>,
// 53 <a><b>ok</b><c x="P"/></a>, 54 <a><b>ok</b><!--P--></a>, 55 <a><b>ok</b><c>P</c></a>, 56 <a><b>ok</b><![CDATA[P]]></a>,
// 57 <a/> followed by a second processing instruction P after the root, 58 <a><b>ok</b><?pi P?></a>; 59 form 51 as XmlNode;
// 60 element <a><b><?pi P?></b></a>, 61 form 60 as XmlNode, 62 a document holding form 60, 63 element <a><b><c><?pi P?></c></b></a>,
// 64 element <a>t<?pi P?></a> (after a text sibling), 65 element <a><b><c>ok</c><?pi P?></b></a>, 66 a document with <?pi ok?> first
// holding form 60;
// 67 element <a><b>ok</b><c xmlns="urn:x" x="P"/></a>, 68 element <a><b>ok</b><c/></a> where c has attribute x in namespace urn:y,
// 69 element <a><c x="1" y="P"/></a>, 70 element <a><b><c x="P"/></b></a>, 71 a document with XmlDeclaration 1.0/utf-8 holding
// <a><b>ok</b><c x="P"/></a>, 72 the same with iso-8859-1, 73 element <a>t<c x="P"/></a>, 74 a document with XmlDeclaration
// 1.0/utf-8 holding <a x="P"/>, 75 element a in namespace urn:x with own attribute x="P", 76 element <a><b>ok</b><c x="P"/></a>
// where the attribute is added with Add(XmlAttribute.Create('x', P)).
codeunit 77592 "XML StreamState Kinds More"
{
    [TryFunction]
    procedure TryWrite(Form: Integer; Payload: Text; var OutS: OutStream)
    begin
        Write(Form, Payload, OutS);
    end;

    procedure Write(Form: Integer; Payload: Text; var OutS: OutStream)
    var
        Kinds: Codeunit "XML StreamState Kinds";
        Doc: XmlDocument;
        Elem: XmlElement;
        B: XmlElement;
        C: XmlElement;
    begin
        if Form < 41 then begin
            Kinds.Write(Form, Payload, OutS);
            exit;
        end;
        case Form of
            41:
                DeclDoc('utf-8', Tree(Payload)).AsXmlNode().WriteTo(OutS);
            42:
                DeclDoc('iso-8859-1', Tree(Payload)).AsXmlNode().WriteTo(OutS);
            43:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(XmlProcessingInstruction.Create('pi', Payload));
                    Doc.Add(XmlElement.Create('a'));
                    Doc.AsXmlNode().WriteTo(OutS);
                end;
            51:
                PiDoc(AttrElem('a', '', Payload)).WriteTo(OutS);
            52:
                PiDoc(XmlElement.Create('a', '', Payload)).WriteTo(OutS);
            53:
                PiDoc(ChildAttrTree(Payload)).WriteTo(OutS);
            54:
                begin
                    Elem := OkElem();
                    Elem.Add(XmlComment.Create(Payload));
                    PiDoc(Elem).WriteTo(OutS);
                end;
            55:
                PiDoc(Tree(Payload)).WriteTo(OutS);
            56:
                begin
                    Elem := OkElem();
                    Elem.Add(XmlCData.Create(Payload));
                    PiDoc(Elem).WriteTo(OutS);
                end;
            57:
                begin
                    Doc := PiDoc(XmlElement.Create('a'));
                    Doc.Add(XmlProcessingInstruction.Create('pi', Payload));
                    Doc.WriteTo(OutS);
                end;
            58:
                begin
                    Elem := OkElem();
                    Elem.Add(XmlProcessingInstruction.Create('pi', Payload));
                    PiDoc(Elem).WriteTo(OutS);
                end;
            59:
                PiDoc(AttrElem('a', '', Payload)).AsXmlNode().WriteTo(OutS);
            60:
                PiLevel2(Payload).WriteTo(OutS);
            61:
                PiLevel2(Payload).AsXmlNode().WriteTo(OutS);
            62:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(PiLevel2(Payload));
                    Doc.WriteTo(OutS);
                end;
            63:
                begin
                    C := XmlElement.Create('c');
                    C.Add(XmlProcessingInstruction.Create('pi', Payload));
                    B := XmlElement.Create('b');
                    B.Add(C);
                    Elem := XmlElement.Create('a');
                    Elem.Add(B);
                    Elem.WriteTo(OutS);
                end;
            64:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.Add(XmlText.Create('t'));
                    Elem.Add(XmlProcessingInstruction.Create('pi', Payload));
                    Elem.WriteTo(OutS);
                end;
            65:
                begin
                    B := XmlElement.Create('b');
                    B.Add(XmlElement.Create('c', '', 'ok'));
                    B.Add(XmlProcessingInstruction.Create('pi', Payload));
                    Elem := XmlElement.Create('a');
                    Elem.Add(B);
                    Elem.WriteTo(OutS);
                end;
            66:
                PiDoc(PiLevel2(Payload)).WriteTo(OutS);
            67:
                begin
                    Elem := OkElem();
                    Elem.Add(AttrElem('c', 'urn:x', Payload));
                    Elem.WriteTo(OutS);
                end;
            68:
                begin
                    C := XmlElement.Create('c');
                    C.SetAttribute('x', 'urn:y', Payload);
                    Elem := OkElem();
                    Elem.Add(C);
                    Elem.WriteTo(OutS);
                end;
            69:
                begin
                    C := XmlElement.Create('c');
                    C.SetAttribute('x', '1');
                    C.SetAttribute('y', Payload);
                    Elem := XmlElement.Create('a');
                    Elem.Add(C);
                    Elem.WriteTo(OutS);
                end;
            70:
                begin
                    B := XmlElement.Create('b');
                    B.Add(AttrElem('c', '', Payload));
                    Elem := XmlElement.Create('a');
                    Elem.Add(B);
                    Elem.WriteTo(OutS);
                end;
            71:
                DeclDoc('utf-8', ChildAttrTree(Payload)).WriteTo(OutS);
            72:
                DeclDoc('iso-8859-1', ChildAttrTree(Payload)).WriteTo(OutS);
            73:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.Add(XmlText.Create('t'));
                    Elem.Add(AttrElem('c', '', Payload));
                    Elem.WriteTo(OutS);
                end;
            74:
                DeclDoc('utf-8', AttrElem('a', '', Payload)).WriteTo(OutS);
            75:
                AttrElem('a', 'urn:x', Payload).WriteTo(OutS);
            76:
                begin
                    C := XmlElement.Create('c');
                    C.Add(XmlAttribute.Create('x', Payload));
                    Elem := OkElem();
                    Elem.Add(C);
                    Elem.WriteTo(OutS);
                end;
        end;
    end;

    procedure Bad(): Text
    var
        Kinds: Codeunit "XML StreamState Kinds";
    begin
        exit(Kinds.Bad());
    end;

    // WriteTo of up to three forms (Form3 = 0: two) into one fresh Temp Blob stream, then WriteText('z'). Pattern holds one letter per
    // write: V = a valid payload ('one', 'two', 'six'), S = U+0001 in the payload. Returns per write ok or E[error code] and the length
    // after it, then the length after WriteText('z') and the bytes.
    procedure Sequence(Form1: Integer; Form2: Integer; Form3: Integer; Pattern: Text): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Bytes: Codeunit "XML StreamState Bytes";
        OutS: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        S := Step(Form1, CopyStr(Pattern, 1, 1), 'one', OutS, TempBlob);
        S += ' ' + Step(Form2, CopyStr(Pattern, 2, 1), 'two', OutS, TempBlob);
        if Form3 <> 0 then
            S += ' ' + Step(Form3, CopyStr(Pattern, 3, 1), 'six', OutS, TempBlob);
        OutS.WriteText('z');
        exit(S + ' z=' + Format(TempBlob.Length()) + ' ' + Bytes.Dump(TempBlob));
    end;

    local procedure Step(Form: Integer; Letter: Text; Valid: Text; var OutS: OutStream; var TempBlob: Codeunit "Temp Blob"): Text
    var
        Payload: Text;
        S: Text;
    begin
        Payload := Valid;
        if Letter = 'S' then
            Payload := Bad();
        ClearLastError();
        if TryWrite(Form, Payload, OutS) then
            S := 'ok'
        else
            S := 'E[' + GetLastErrorCode() + ']';
        ClearLastError();
        exit(S + '=' + Format(TempBlob.Length()));
    end;

    local procedure Tree(Payload: Text) Elem: XmlElement
    begin
        Elem := OkElem();
        Elem.Add(XmlElement.Create('c', '', Payload));
    end;

    local procedure OkElem() Elem: XmlElement
    begin
        Elem := XmlElement.Create('a');
        Elem.Add(XmlElement.Create('b', '', 'ok'));
    end;

    local procedure ChildAttrTree(Payload: Text) Elem: XmlElement
    begin
        Elem := OkElem();
        Elem.Add(AttrElem('c', '', Payload));
    end;

    local procedure AttrElem(Name: Text; Ns: Text; Payload: Text) Elem: XmlElement
    begin
        if Ns = '' then
            Elem := XmlElement.Create(Name)
        else
            Elem := XmlElement.Create(Name, Ns);
        Elem.SetAttribute('x', Payload);
    end;

    local procedure PiLevel2(Payload: Text) Elem: XmlElement
    var
        B: XmlElement;
    begin
        B := XmlElement.Create('b');
        B.Add(XmlProcessingInstruction.Create('pi', Payload));
        Elem := XmlElement.Create('a');
        Elem.Add(B);
    end;

    local procedure DeclDoc(Encoding: Text; Root: XmlElement) Doc: XmlDocument
    begin
        Doc := XmlDocument.Create();
        Doc.SetDeclaration(XmlDeclaration.Create('1.0', Encoding, ''));
        Doc.Add(Root);
    end;

    local procedure PiDoc(Root: XmlElement) Doc: XmlDocument
    begin
        Doc := XmlDocument.Create();
        Doc.Add(XmlProcessingInstruction.Create('pi', 'ok'));
        Doc.Add(Root);
    end;
}
