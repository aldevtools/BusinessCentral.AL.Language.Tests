// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnode/xmlnode-writeto-outstream-method
//   and the WriteTo(OutStream) methods of XmlElement, XmlDocument, XmlAttribute, XmlComment, XmlCData, XmlProcessingInstruction
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"; codeunit 77589 "XML StreamState Bytes" (XmlStreamBytes.al);
//   codeunit 77588 "XML StreamState Writers" (XmlWriteToStreamWriters.al).
// Probe (al-runner issue 10084, review of the runner change for 10094), written against BC 29.0, 28.5 and 27.5 (same values on all three):
//   - 77586: more WriteTo receivers, each with U+0001 in its payload and with a valid payload, into a fresh Temp Blob stream and into a
//     stream that holds WriteText('abc'): an XmlNode that holds an attribute, a comment, CDATA, a processing instruction or a document;
//     an element whose own first (or second) attribute holds U+0001, alone, as XmlNode, with a child and as the root of a document;
//     a processing instruction inside an element (last child, first child), inside a document, and at document level; an XmlText child.
//     Records the error, the stream length after it, after WriteText('z'), after a valid WriteTo into the same stream, and the bytes.
//   - 77587: two WriteTo calls into one stream (document twice, element twice, attribute twice, and mixed kinds), valid and with
//     U+0001 in the second one. Records the lengths after each call and after WriteText('z'), and the bytes.
//   Facts: an XmlNode that holds an attribute, comment, CDATA, processing instruction or document gives the same lengths, bytes and
//   error as the direct type of that node. Every U+0001 raises NavNCLArgumentException (code Argument), also in the first attribute
//   of the receiver element and in a processing instruction below an element or a document; the bytes before the bad character stay
//   in the stream (an attribute with U+0001 writes nothing). WriteTo writes at the position of the stream and leaves the position
//   where it was, with the UTF-8 BOM when that position is 0; an attribute has no BOM and moves the position past its bytes. So a
//   second WriteTo (document, element, comment, CDATA, processing instruction or text) starts at byte 0 again with the BOM and
//   overwrites the first; the bytes of a longer first write stay behind it. Two attributes follow each other.
// BC versions: 27, 28, 29
// local object: more receivers for WriteTo(OutStream) (no test codeunit). Forms 1-16 are those of "XML StreamState Writers".
// 21 XmlAttribute x=P as XmlNode, 22 XmlComment P as XmlNode, 23 XmlCData P as XmlNode, 24 XmlProcessingInstruction pi P as XmlNode,
// 25 a document holding <a><b>ok</b><c>P</c></a> as XmlNode, 26 element <a x="P"/> (own first attribute), 27 element <a x="1" y="P"/>
// (own second attribute), 28 a document holding <a x="P"/>, 29 element <a><b>ok</b><?pi P?></a>, 30 a document holding that element,
// 31 a document with a processing instruction child P before the root <a/>, 32 element <a x="P"/> as XmlNode, 33 element 29 as XmlNode,
// 34 element <a x="P"><b>ok</b></a> (own first attribute and a child), 35 XmlText P as a child of <a>, 36 element <a/> holding PI child as
// the first child.
codeunit 77590 "XML StreamState Kinds"
{
    [TryFunction]
    procedure TryWrite(Form: Integer; Payload: Text; var OutS: OutStream)
    begin
        Write(Form, Payload, OutS);
    end;

    procedure Write(Form: Integer; Payload: Text; var OutS: OutStream)
    var
        Writers: Codeunit "XML StreamState Writers";
        Doc: XmlDocument;
        Elem: XmlElement;
        Com: XmlComment;
        CData: XmlCData;
        PI: XmlProcessingInstruction;
        Attr: XmlAttribute;
    begin
        case Form of
            1 .. 16:
                Writers.Write(Form, Payload, OutS);
            21:
                begin
                    Attr := XmlAttribute.Create('x', Payload);
                    Attr.AsXmlNode().WriteTo(OutS);
                end;
            22:
                begin
                    Com := XmlComment.Create(Payload);
                    Com.AsXmlNode().WriteTo(OutS);
                end;
            23:
                begin
                    CData := XmlCData.Create(Payload);
                    CData.AsXmlNode().WriteTo(OutS);
                end;
            24:
                begin
                    PI := XmlProcessingInstruction.Create('pi', Payload);
                    PI.AsXmlNode().WriteTo(OutS);
                end;
            25:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(Tree(Payload));
                    Doc.AsXmlNode().WriteTo(OutS);
                end;
            26:
                OwnAttr(Payload, false).WriteTo(OutS);
            27:
                OwnAttr(Payload, true).WriteTo(OutS);
            28:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(OwnAttr(Payload, false));
                    Doc.WriteTo(OutS);
                end;
            29:
                PiTree(Payload).WriteTo(OutS);
            30:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(PiTree(Payload));
                    Doc.WriteTo(OutS);
                end;
            31:
                begin
                    Doc := XmlDocument.Create();
                    PI := XmlProcessingInstruction.Create('pi', Payload);
                    Doc.Add(PI);
                    Doc.Add(XmlElement.Create('a'));
                    Doc.WriteTo(OutS);
                end;
            32:
                OwnAttr(Payload, false).AsXmlNode().WriteTo(OutS);
            33:
                PiTree(Payload).AsXmlNode().WriteTo(OutS);
            34:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.SetAttribute('x', Payload);
                    Elem.Add(XmlElement.Create('b', '', 'ok'));
                    Elem.WriteTo(OutS);
                end;
            35:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.Add(XmlText.Create(Payload));
                    Elem.WriteTo(OutS);
                end;
            36:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.Add(XmlProcessingInstruction.Create('pi', Payload));
                    Elem.Add(XmlElement.Create('b', '', 'ok'));
                    Elem.WriteTo(OutS);
                end;
        end;
    end;

    procedure Bad(): Text
    var
        Writers: Codeunit "XML StreamState Writers";
    begin
        exit(Writers.Bad());
    end;

    local procedure Tree(Payload: Text) Elem: XmlElement
    begin
        Elem := XmlElement.Create('a');
        Elem.Add(XmlElement.Create('b', '', 'ok'));
        Elem.Add(XmlElement.Create('c', '', Payload));
    end;

    local procedure OwnAttr(Payload: Text; Second: Boolean) Elem: XmlElement
    begin
        Elem := XmlElement.Create('a');
        if Second then begin
            Elem.SetAttribute('x', '1');
            Elem.SetAttribute('y', Payload);
        end else
            Elem.SetAttribute('x', Payload);
    end;

    local procedure PiTree(Payload: Text) Elem: XmlElement
    begin
        Elem := XmlElement.Create('a');
        Elem.Add(XmlElement.Create('b', '', 'ok'));
        Elem.Add(XmlProcessingInstruction.Create('pi', Payload));
    end;
}

codeunit 77586 "XML WriteTo Receivers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Bytes: Codeunit "XML StreamState Bytes";
        Kinds: Codeunit "XML StreamState Kinds";

    // Per form: (1) a fresh Temp Blob stream, WriteTo with U+0001 in the payload, then WriteText('z'), then a valid WriteTo into the
    // same stream; (2) the same into a new stream with a valid payload; (3) a stream holding WriteText('abc'), WriteTo with
    // U+0001, then WriteText('z'); (4) a stream holding WriteText('abc'), a valid WriteTo, then WriteText('z').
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
        if Kinds.TryWrite(Form, Kinds.Bad(), OutS) then
            S := 'ok'
        else
            S := 'E[' + GetLastErrorText() + '|' + GetLastErrorCode() + ']';
        ClearLastError();
        S += ' after=' + Format(TempBlob.Length());
        OutS.WriteText('z');
        S += ' z=' + Format(TempBlob.Length());
        if Kinds.TryWrite(Form, 'xoky', OutS) then
            S += ' valid=' + Format(TempBlob.Length())
        else
            S += ' valid E[' + GetLastErrorCode() + ']';
        ClearLastError();
        Observer.Observe(Name, S);
        Observer.Observe(Name + ' bytes', Bytes.Dump(TempBlob));

        Fresh.CreateOutStream(FreshOutS);
        if Kinds.TryWrite(Form, 'xoky', FreshOutS) then
            Observer.Observe(Name + ' fresh', Bytes.Dump(Fresh))
        else
            Observer.Observe(Name + ' fresh', 'E[' + GetLastErrorCode() + ']');
        ClearLastError();

        PrefBad.CreateOutStream(PrefBadS);
        PrefBadS.WriteText('abc');
        if Kinds.TryWrite(Form, Kinds.Bad(), PrefBadS) then
            S := 'ok'
        else
            S := 'E[' + GetLastErrorCode() + ']';
        ClearLastError();
        S += ' after=' + Format(PrefBad.Length());
        PrefBadS.WriteText('z');
        S += ' z=' + Format(PrefBad.Length());
        Observer.Observe(Name + ' prefix bad', S);
        Observer.Observe(Name + ' prefix bad bytes', Bytes.Dump(PrefBad));

        PrefOk.CreateOutStream(PrefOkS);
        PrefOkS.WriteText('abc');
        if Kinds.TryWrite(Form, 'xoky', PrefOkS) then
            S := 'ok'
        else
            S := 'E[' + GetLastErrorCode() + ']';
        ClearLastError();
        S += ' after=' + Format(PrefOk.Length());
        PrefOkS.WriteText('z');
        S += ' z=' + Format(PrefOk.Length());
        Observer.Observe(Name + ' prefix valid', S);
        Observer.Observe(Name + ' prefix valid bytes', Bytes.Dump(PrefOk));
    end;

    [Test]
    procedure NodeOf_Attribute_Comment()
    begin
        Cell('attribute node', 21);
        Cell('comment node', 22);
        Observer.Expect('attribute node', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=0 z=1 valid=9');
        Observer.Expect('attribute node bytes', '7A783D22786F6B7922');
        Observer.Expect('attribute node fresh', '783D22786F6B7922');
        Observer.Expect('attribute node prefix bad', 'E[Argument] after=3 z=4');
        Observer.Expect('attribute node prefix bad bytes', '6162637A');
        Observer.Expect('attribute node prefix valid', 'ok after=11 z=12');
        Observer.Expect('attribute node prefix valid bytes', '616263783D22786F6B79227A');
        Observer.Expect('comment node', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=7 z=7 valid=12');
        Observer.Expect('comment node bytes', '7A3C212D2D786F6B792D2D3E');
        Observer.Expect('comment node fresh', 'EFBBBF3C212D2D786F6B792D2D3E');
        Observer.Expect('comment node prefix bad', 'E[Argument] after=7 z=7');
        Observer.Expect('comment node prefix bad bytes', '6162637A212D2D');
        Observer.Expect('comment node prefix valid', 'ok after=14 z=14');
        Observer.Expect('comment node prefix valid bytes', '6162637A212D2D786F6B792D2D3E');
        Observer.Verify();
    end;

    [Test]
    procedure NodeOf_CData_PI()
    begin
        Cell('cdata node', 23);
        Cell('pi node', 24);
        Observer.Expect('cdata node', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=12 z=12 valid=17');
        Observer.Expect('cdata node bytes', '7A3C215B43444154415B786F6B795D5D3E');
        Observer.Expect('cdata node fresh', 'EFBBBF3C215B43444154415B786F6B795D5D3E');
        Observer.Expect('cdata node prefix bad', 'E[Argument] after=12 z=12');
        Observer.Expect('cdata node prefix bad bytes', '6162637A215B43444154415B');
        Observer.Expect('cdata node prefix valid', 'ok after=19 z=19');
        Observer.Expect('cdata node prefix valid bytes', '6162637A215B43444154415B786F6B795D5D3E');
        Observer.Expect('pi node', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=8 z=8 valid=12');
        Observer.Expect('pi node bytes', '7A3C3F706920786F6B793F3E');
        Observer.Expect('pi node fresh', 'EFBBBF3C3F706920786F6B793F3E');
        Observer.Expect('pi node prefix bad', 'E[Argument] after=8 z=8');
        Observer.Expect('pi node prefix bad bytes', '6162637A3F706920');
        Observer.Expect('pi node prefix valid', 'ok after=14 z=14');
        Observer.Expect('pi node prefix valid bytes', '6162637A3F706920786F6B793F3E');
        Observer.Verify();
    end;

    [Test]
    procedure NodeOf_Document()
    begin
        Cell('document node', 25);
        Observer.Expect('document node', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=66 z=66 valid=78');
        Observer.Expect('document node bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('document node fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Expect('document node prefix bad', 'E[Argument] after=66 z=66');
        Observer.Expect('document node prefix bad bytes', '6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document node prefix valid', 'ok after=80 z=80');
        Observer.Expect('document node prefix valid bytes', '6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E786F6B793C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure ElementOwnAttribute_First()
    begin
        Cell('own attr', 26);
        Cell('own attr node', 32);
        Cell('own attr child', 34);
        Observer.Expect('own attr', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=9 z=9 valid=15');
        Observer.Expect('own attr bytes', '7A3C6120783D22786F6B7922202F3E');
        Observer.Expect('own attr fresh', 'EFBBBF3C6120783D22786F6B7922202F3E');
        Observer.Expect('own attr prefix bad', 'E[Argument] after=9 z=9');
        Observer.Expect('own attr prefix bad bytes', '6162637A6120783D22');
        Observer.Expect('own attr prefix valid', 'ok after=17 z=17');
        Observer.Expect('own attr prefix valid bytes', '6162637A6120783D22786F6B7922202F3E');
        Observer.Expect('own attr node', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=9 z=9 valid=15');
        Observer.Expect('own attr node bytes', '7A3C6120783D22786F6B7922202F3E');
        Observer.Expect('own attr node fresh', 'EFBBBF3C6120783D22786F6B7922202F3E');
        Observer.Expect('own attr node prefix bad', 'E[Argument] after=9 z=9');
        Observer.Expect('own attr node prefix bad bytes', '6162637A6120783D22');
        Observer.Expect('own attr node prefix valid', 'ok after=17 z=17');
        Observer.Expect('own attr node prefix valid bytes', '6162637A6120783D22786F6B7922202F3E');
        Observer.Expect('own attr child', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=9 z=9 valid=32');
        Observer.Expect('own attr child bytes', '7A3C6120783D22786F6B79223E0D0A20203C623E6F6B3C2F623E0D0A3C2F613E');
        Observer.Expect('own attr child fresh', 'EFBBBF3C6120783D22786F6B79223E0D0A20203C623E6F6B3C2F623E0D0A3C2F613E');
        Observer.Expect('own attr child prefix bad', 'E[Argument] after=9 z=9');
        Observer.Expect('own attr child prefix bad bytes', '6162637A6120783D22');
        Observer.Expect('own attr child prefix valid', 'ok after=34 z=34');
        Observer.Expect('own attr child prefix valid bytes', '6162637A6120783D22786F6B79223E0D0A20203C623E6F6B3C2F623E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure ElementOwnAttribute_Second_InDocument()
    begin
        Cell('own attr second', 27);
        Cell('document own attr', 28);
        Observer.Expect('own attr second', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=15 z=15 valid=21');
        Observer.Expect('own attr second bytes', '7A3C6120783D22312220793D22786F6B7922202F3E');
        Observer.Expect('own attr second fresh', 'EFBBBF3C6120783D22312220793D22786F6B7922202F3E');
        Observer.Expect('own attr second prefix bad', 'E[Argument] after=15 z=15');
        Observer.Expect('own attr second prefix bad bytes', '6162637A6120783D22312220793D22');
        Observer.Expect('own attr second prefix valid', 'ok after=23 z=23');
        Observer.Expect('own attr second prefix valid bytes', '6162637A6120783D22312220793D22786F6B7922202F3E');
        Observer.Expect('document own attr', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=49 z=49 valid=55');
        Observer.Expect('document own attr bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C6120783D22786F6B7922202F3E');
        Observer.Expect('document own attr fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C6120783D22786F6B7922202F3E');
        Observer.Expect('document own attr prefix bad', 'E[Argument] after=49 z=49');
        Observer.Expect('document own attr prefix bad bytes', '6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C6120783D22');
        Observer.Expect('document own attr prefix valid', 'ok after=57 z=57');
        Observer.Expect('document own attr prefix valid bytes', '6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C6120783D22786F6B7922202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PiInElement()
    begin
        Cell('element pi', 29);
        Observer.Expect('element pi', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=28 z=28 valid=38');
        Observer.Expect('element pi bytes', '7A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C3F706920786F6B793F3E0D0A3C2F613E');
        Observer.Expect('element pi fresh', 'EFBBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C3F706920786F6B793F3E0D0A3C2F613E');
        Observer.Expect('element pi prefix bad', 'E[Argument] after=28 z=28');
        Observer.Expect('element pi prefix bad bytes', '6162637A613E0D0A20203C623E6F6B3C2F623E0D0A20203C3F706920');
        Observer.Expect('element pi prefix valid', 'ok after=40 z=40');
        Observer.Expect('element pi prefix valid bytes', '6162637A613E0D0A20203C623E6F6B3C2F623E0D0A20203C3F706920786F6B793F3E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure PiInElement_InDocument()
    begin
        Cell('document element pi', 30);
        Observer.Expect('document element pi', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=68 z=68 valid=78');
        Observer.Expect('document element pi bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C3F706920786F6B793F3E0D0A3C2F613E');
        Observer.Expect('document element pi fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C3F706920786F6B793F3E0D0A3C2F613E');
        Observer.Expect('document element pi prefix bad', 'E[Argument] after=68 z=68');
        Observer.Expect('document element pi prefix bad bytes', '6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C3F706920');
        Observer.Expect('document element pi prefix valid', 'ok after=80 z=80');
        Observer.Expect('document element pi prefix valid bytes', '6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C3F706920786F6B793F3E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure PiAtDocumentLevel()
    begin
        Cell('document pi', 31);
        Observer.Expect('document pi', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=48 z=48 valid=59');
        Observer.Expect('document pi bytes', '7A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920786F6B793F3E0D0A3C61202F3E');
        Observer.Expect('document pi fresh', 'EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920786F6B793F3E0D0A3C61202F3E');
        Observer.Expect('document pi prefix bad', 'E[Argument] after=48 z=48');
        Observer.Expect('document pi prefix bad bytes', '6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('document pi prefix valid', 'ok after=61 z=61');
        Observer.Expect('document pi prefix valid bytes', '6162637A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920786F6B793F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PiInElement_AsNode_First()
    begin
        Cell('element pi node', 33);
        Cell('element pi first', 36);
        Cell('element text', 35);
        Observer.Expect('element pi node', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=28 z=28 valid=38');
        Observer.Expect('element pi node bytes', '7A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C3F706920786F6B793F3E0D0A3C2F613E');
        Observer.Expect('element pi node fresh', 'EFBBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C3F706920786F6B793F3E0D0A3C2F613E');
        Observer.Expect('element pi node prefix bad', 'E[Argument] after=28 z=28');
        Observer.Expect('element pi node prefix bad bytes', '6162637A613E0D0A20203C623E6F6B3C2F623E0D0A20203C3F706920');
        Observer.Expect('element pi node prefix valid', 'ok after=40 z=40');
        Observer.Expect('element pi node prefix valid bytes', '6162637A613E0D0A20203C623E6F6B3C2F623E0D0A20203C3F706920786F6B793F3E0D0A3C2F613E');
        Observer.Expect('element pi first', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=15 z=15 valid=38');
        Observer.Expect('element pi first bytes', '7A3C613E0D0A20203C3F706920786F6B793F3E0D0A20203C623E6F6B3C2F623E0D0A3C2F613E');
        Observer.Expect('element pi first fresh', 'EFBBBF3C613E0D0A20203C3F706920786F6B793F3E0D0A20203C623E6F6B3C2F623E0D0A3C2F613E');
        Observer.Expect('element pi first prefix bad', 'E[Argument] after=15 z=15');
        Observer.Expect('element pi first prefix bad bytes', '6162637A613E0D0A20203C3F706920');
        Observer.Expect('element pi first prefix valid', 'ok after=40 z=40');
        Observer.Expect('element pi first prefix valid bytes', '6162637A613E0D0A20203C3F706920786F6B793F3E0D0A20203C623E6F6B3C2F623E0D0A3C2F613E');
        Observer.Expect('element text', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument] after=6 z=6 valid=12');
        Observer.Expect('element text bytes', '7A3C613E786F6B793C2F613E');
        Observer.Expect('element text fresh', 'EFBBBF3C613E786F6B793C2F613E');
        Observer.Expect('element text prefix bad', 'E[Argument] after=6 z=6');
        Observer.Expect('element text prefix bad bytes', '6162637A613E');
        Observer.Expect('element text prefix valid', 'ok after=14 z=14');
        Observer.Expect('element text prefix valid bytes', '6162637A613E786F6B793C2F613E');
        Observer.Verify();
    end;
}

codeunit 77587 "XML WriteTo Twice"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Bytes: Codeunit "XML StreamState Bytes";
        Kinds: Codeunit "XML StreamState Kinds";

    // A valid WriteTo of form A (payload 'one') into a fresh stream, then a valid WriteTo of form B (payload 'two') into the same
    // stream, then WriteText('z'); the length after each step and the bytes. Then the same with U+0001 in the second payload.
    local procedure Cell(Name: Text; A: Integer; B: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        Bad: Codeunit "Temp Blob";
        OutS: OutStream;
        BadS: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        Kinds.TryWrite(A, 'one', OutS);
        S := 'first=' + Format(TempBlob.Length());
        if Kinds.TryWrite(B, 'two', OutS) then
            S += ' second=' + Format(TempBlob.Length())
        else
            S += ' second E[' + GetLastErrorCode() + ']';
        ClearLastError();
        OutS.WriteText('z');
        S += ' z=' + Format(TempBlob.Length());
        Observer.Observe(Name, S);
        Observer.Observe(Name + ' bytes', Bytes.Dump(TempBlob));

        Bad.CreateOutStream(BadS);
        Kinds.TryWrite(A, 'one', BadS);
        if Kinds.TryWrite(B, Kinds.Bad(), BadS) then
            S := 'ok'
        else
            S := 'E[' + GetLastErrorCode() + ']';
        ClearLastError();
        S += ' after=' + Format(Bad.Length());
        BadS.WriteText('z');
        S += ' z=' + Format(Bad.Length());
        Observer.Observe(Name + ' bad second', S);
        Observer.Observe(Name + ' bad second bytes', Bytes.Dump(Bad));
    end;

    [Test]
    procedure Document_Document()
    begin
        Cell('document document', 2, 2);
        Cell('document element', 2, 1);
        Cell('element document', 1, 2);
        Observer.Expect('document document', 'first=79 second=79 z=79');
        Observer.Expect('document document bytes', '7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document document bad second', 'E[Argument] after=79 z=79');
        Observer.Expect('document document bad second bytes', '7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document element', 'first=79 second=79 z=79');
        Observer.Expect('document element bytes', '7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document element bad second', 'E[Argument] after=79 z=79');
        Observer.Expect('document element bad second bytes', '7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element document', 'first=39 second=79 z=79');
        Observer.Expect('element document bytes', '7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element document bad second', 'E[Argument] after=66 z=66');
        Observer.Expect('element document bad second bytes', '7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Element()
    begin
        Cell('element element', 1, 1);
        Cell('node node', 3, 3);
        Cell('element node', 1, 3);
        Observer.Expect('element element', 'first=39 second=39 z=39');
        Observer.Expect('element element bytes', '7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element element bad second', 'E[Argument] after=39 z=39');
        Observer.Expect('element element bad second bytes', '7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('node node', 'first=39 second=39 z=39');
        Observer.Expect('node node bytes', '7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('node node bad second', 'E[Argument] after=39 z=39');
        Observer.Expect('node node bad second bytes', '7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element node', 'first=39 second=39 z=39');
        Observer.Expect('element node bytes', '7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element node bad second', 'E[Argument] after=39 z=39');
        Observer.Expect('element node bad second bytes', '7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Attribute()
    begin
        Cell('attribute attribute', 8, 8);
        Cell('attribute node attribute node', 21, 21);
        Cell('attribute element', 8, 1);
        Cell('element attribute', 1, 8);
        Observer.Expect('attribute attribute', 'first=7 second=14 z=15');
        Observer.Expect('attribute attribute bytes', '783D226F6E6522783D2274776F227A');
        Observer.Expect('attribute attribute bad second', 'E[Argument] after=7 z=8');
        Observer.Expect('attribute attribute bad second bytes', '783D226F6E65227A');
        Observer.Expect('attribute node attribute node', 'first=7 second=14 z=15');
        Observer.Expect('attribute node attribute node bytes', '783D226F6E6522783D2274776F227A');
        Observer.Expect('attribute node attribute node bad second', 'E[Argument] after=7 z=8');
        Observer.Expect('attribute node attribute node bad second bytes', '783D226F6E65227A');
        Observer.Expect('attribute element', 'first=7 second=43 z=43');
        Observer.Expect('attribute element bytes', '783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element bad second', 'E[Argument] after=30 z=30');
        Observer.Expect('attribute element bad second bytes', '783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element attribute', 'first=39 second=39 z=39');
        Observer.Expect('element attribute bytes', '783D2274776F227A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute bad second', 'E[Argument] after=39 z=39');
        Observer.Expect('element attribute bad second bytes', '7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_CData_PI_Twice()
    begin
        Cell('comment comment', 5, 5);
        Cell('cdata cdata', 6, 6);
        Cell('pi pi', 7, 7);
        Cell('comment node comment node', 22, 22);
        Observer.Expect('comment comment', 'first=13 second=13 z=13');
        Observer.Expect('comment comment bytes', '7ABBBF3C212D2D74776F2D2D3E');
        Observer.Expect('comment comment bad second', 'E[Argument] after=13 z=13');
        Observer.Expect('comment comment bad second bytes', '7ABBBF3C212D2D6F6E652D2D3E');
        Observer.Expect('cdata cdata', 'first=18 second=18 z=18');
        Observer.Expect('cdata cdata bytes', '7ABBBF3C215B43444154415B74776F5D5D3E');
        Observer.Expect('cdata cdata bad second', 'E[Argument] after=18 z=18');
        Observer.Expect('cdata cdata bad second bytes', '7ABBBF3C215B43444154415B6F6E655D5D3E');
        Observer.Expect('pi pi', 'first=13 second=13 z=13');
        Observer.Expect('pi pi bytes', '7ABBBF3C3F70692074776F3F3E');
        Observer.Expect('pi pi bad second', 'E[Argument] after=13 z=13');
        Observer.Expect('pi pi bad second bytes', '7ABBBF3C3F7069206F6E653F3E');
        Observer.Expect('comment node comment node', 'first=13 second=13 z=13');
        Observer.Expect('comment node comment node bytes', '7ABBBF3C212D2D74776F2D2D3E');
        Observer.Expect('comment node comment node bad second', 'E[Argument] after=13 z=13');
        Observer.Expect('comment node comment node bad second bytes', '7ABBBF3C212D2D6F6E652D2D3E');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Text_And_Mixed()
    begin
        Cell('text text', 4, 4);
        Cell('text document', 4, 2);
        Cell('document text', 2, 4);
        Cell('pi element', 7, 1);
        Observer.Expect('text text', 'first=6 second=6 z=6');
        Observer.Expect('text text bytes', '7ABBBF74776F');
        Observer.Expect('text text bad second', 'E[Argument] after=6 z=6');
        Observer.Expect('text text bad second bytes', '7ABBBF6F6E65');
        Observer.Expect('text document', 'first=6 second=79 z=79');
        Observer.Expect('text document bytes', '7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text document bad second', 'E[Argument] after=66 z=66');
        Observer.Expect('text document bad second bytes', '7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document text', 'first=79 second=79 z=79');
        Observer.Expect('document text bytes', '7ABBBF74776F6D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document text bad second', 'E[Argument] after=79 z=79');
        Observer.Expect('document text bad second bytes', '7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('pi element', 'first=13 second=39 z=39');
        Observer.Expect('pi element bytes', '7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi element bad second', 'E[Argument] after=26 z=26');
        Observer.Expect('pi element bad second bytes', '7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Verify();
    end;
}
