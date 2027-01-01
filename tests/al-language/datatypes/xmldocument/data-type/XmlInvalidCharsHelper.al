// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Xml Invalid Chars Helper (96920)
// Probe: measured on local BC 27.5, 28.5 and 29.0 service tiers (al-runner issue 10199); every literal asserted below is what those tiers produced. The corpus CI matrix checks the same versions.
// Facts: none (helper). Builds a document with one value at one location and writes it on one path; a cell is "build<stage> code= text=" when building raised (stage 1 = creating the node), "write code= text= result= stream=" when writing raised (result = the Text variable after the call, stream = the bytes already in the OutStream), or "ok <written text>". Characters outside printable ASCII appear as \uXXXX, stream bytes as \xHH.
// BC versions: 27.5, 28.5, 29.0

codeunit 96920 "Xml Invalid Chars Helper"
{
    var
        TempBlob: Codeunit "Temp Blob";
        Stage: Integer;

    procedure Ch(Code: Integer): Text
    var
        C: Text[1];
        P: Text[2];
    begin
        if Code = -1 then begin
            P[1] := 55357;
            P[2] := 56832;
            exit(P);
        end;
        C[1] := Code;
        exit(C);
    end;

    // Every character outside printable ASCII as \uXXXX (CR, LF and TAB included), so an observed text is plain ASCII.
    procedure Esc(Value: Text): Text
    var
        i: Integer;
        Code: Integer;
        Result: Text;
        Hex: Text;
    begin
        Hex := '0123456789ABCDEF';
        for i := 1 to StrLen(Value) do begin
            Code := Value[i];
            if (Code < 32) or (Code > 126) then
                Result += '\u' + CopyStr(Hex, (Code div 4096) + 1, 1) + CopyStr(Hex, ((Code div 256) mod 16) + 1, 1) + CopyStr(Hex, ((Code div 16) mod 16) + 1, 1) + CopyStr(Hex, (Code mod 16) + 1, 1)
            else
                Result += CopyStr(Value, i, 1);
        end;
        exit(Result);
    end;

    // Builds a document whose location Loc holds Value. Stage tells the step that raised: 1 = creating the node, 2 = adding it to its parent, 3 = adding the root to the document.
    [TryFunction]
    procedure TryBuild(Loc: Integer; Value: Text; var Doc: XmlDocument)
    begin
        Build(Loc, Value, Doc);
    end;

    procedure Build(Loc: Integer; Value: Text; var Doc: XmlDocument)
    var
        Root: XmlElement;
        Node: XmlNode;
        Attr: XmlAttribute;
    begin
        Doc := XmlDocument.Create();
        Stage := 1;
        case Loc of
            1:
                Root := XmlElement.Create('a', '', Value);
            8:
                Root := XmlElement.Create(Value);
            12:
                Root := XmlElement.Create('a', Value);
            else
                Root := XmlElement.Create('a');
        end;
        case Loc of
            2:
                Node := XmlText.Create(Value).AsXmlNode();
            3:
                Root.SetAttribute('b', Value);
            4:
                Attr := XmlAttribute.Create('b', Value);
            5:
                Node := XmlComment.Create(Value).AsXmlNode();
            6:
                Node := XmlCData.Create(Value).AsXmlNode();
            7:
                Node := XmlProcessingInstruction.Create('t', Value).AsXmlNode();
            9:
                Root.SetAttribute(Value, 'z');
            10:
                Attr := XmlAttribute.Create(Value, 'z');
            11:
                Node := XmlProcessingInstruction.Create(Value, 'd').AsXmlNode();
        end;
        Stage := 2;
        case Loc of
            2, 5, 6, 7, 11:
                Root.Add(Node);
            4, 10:
                Root.Add(Attr);
        end;
        Stage := 3;
        Doc.Add(Root);
        Stage := 0;
    end;

    procedure BadNode(Loc: Integer; Doc: XmlDocument; var Node: XmlNode)
    var
        Root: XmlElement;
        Attr: XmlAttribute;
    begin
        Doc.GetRoot(Root);
        case Loc of
            3, 4, 9, 10:
                begin
                    Root.Attributes().Get(1, Attr);
                    Node := Attr.AsXmlNode();
                end;
            2, 5, 6, 7, 11:
                Root.GetChildNodes().Get(1, Node);
            else
                Node := Root.AsXmlNode();
        end;
    end;

    // The bytes in the stream: printable ASCII as is, every other byte as \xHH.
    procedure ReadBack(): Text
    var
        InS: InStream;
        B: Byte;
        Code: Integer;
        C: Text[1];
        Hex: Text;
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

    [TryFunction]
    procedure TryWrite(Path: Integer; Loc: Integer; Doc: XmlDocument; var Result: Text)
    begin
        Write(Path, Loc, Doc, Result);
    end;

    procedure Write(Path: Integer; Loc: Integer; Doc: XmlDocument; var Result: Text)
    var
        Root: XmlElement;
        Node: XmlNode;
        Nodes: XmlNodeList;
        Opt: XmlWriteOptions;
        OutS: OutStream;
        Part: Text;
    begin
        Doc.GetRoot(Root);
        Clear(TempBlob);
        Opt.PreserveWhitespace(true);
        case Path of
            1:
                Doc.WriteTo(Result);
            2:
                begin
                    TempBlob.CreateOutStream(OutS);
                    Doc.WriteTo(OutS);
                    Result := ReadBack();
                end;
            3:
                Root.WriteTo(Result);
            4:
                begin
                    TempBlob.CreateOutStream(OutS);
                    Root.WriteTo(OutS);
                    Result := ReadBack();
                end;
            5:
                begin
                    BadNode(Loc, Doc, Node);
                    Node.WriteTo(Result);
                end;
            6:
                begin
                    BadNode(Loc, Doc, Node);
                    TempBlob.CreateOutStream(OutS);
                    Node.WriteTo(OutS);
                    Result := ReadBack();
                end;
            7:
                Doc.WriteTo(Opt, Result);
            8:
                begin
                    TempBlob.CreateOutStream(OutS);
                    Doc.WriteTo(Opt, OutS);
                    Result := ReadBack();
                end;
            9:
                begin
                    Nodes := Doc.GetChildNodes();
                    foreach Node in Nodes do begin
                        Node.WriteTo(Part);
                        Result += Part + '|';
                    end;
                end;
            10:
                Result := Root.InnerXml();
            11:
                begin
                    BadNode(Loc, Doc, Node);
                    TypedWrite(Node, Result);
                end;
        end;
    end;

    // The WriteTo of the node's own type (XmlAttribute, XmlText, XmlComment, XmlCData, XmlProcessingInstruction, XmlElement).
    local procedure TypedWrite(Node: XmlNode; var Result: Text)
    begin
        case true of
            Node.IsXmlAttribute():
                Node.AsXmlAttribute().WriteTo(Result);
            Node.IsXmlText():
                Node.AsXmlText().WriteTo(Result);
            Node.IsXmlComment():
                Node.AsXmlComment().WriteTo(Result);
            Node.IsXmlCData():
                Node.AsXmlCData().WriteTo(Result);
            Node.IsXmlProcessingInstruction():
                Node.AsXmlProcessingInstruction().WriteTo(Result);
            Node.IsXmlElement():
                Node.AsXmlElement().WriteTo(Result);
        end;
    end;

    // The text up to the first CR or LF (an error text that carries a .NET stack trace below its first line).
    procedure FirstLine(Value: Text): Text
    var
        Cr: Text[1];
        Lf: Text[1];
        At: Integer;
    begin
        Cr[1] := 13;
        Lf[1] := 10;
        At := StrPos(Value, Lf);
        if At > 0 then
            Value := CopyStr(Value, 1, At - 1);
        At := StrPos(Value, Cr);
        if At > 0 then
            Value := CopyStr(Value, 1, At - 1);
        exit(Esc(Value));
    end;

    procedure Cell(Loc: Integer; Code: Integer; Path: Integer): Text
    var
        Doc: XmlDocument;
        Result: Text;
    begin
        ClearLastError();
        Stage := 0;
        if not TryBuild(Loc, 'x' + Ch(Code) + 'y', Doc) then
            exit('build' + Format(Stage) + ' code=' + GetLastErrorCode() + ' text=' + Esc(GetLastErrorText()));
        Result := '';
        if not TryWrite(Path, Loc, Doc, Result) then
            exit('write code=' + GetLastErrorCode() + ' text=' + Esc(GetLastErrorText()) + ' result=' + Esc(Result) + ' stream=' + ReadBack());
        if Path in [2, 4, 6, 8] then
            exit('ok ' + Result);
        exit('ok ' + Esc(Result));
    end;
}
