// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-data-type
// Scope: in-scope
// Fixtures used: none
// Probe: measured on a local BC 28.5 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: a character XML does not allow makes every WriteTo raise; a Text variable stays unchanged; a stream keeps the bytes written before the bad value
// BC versions: 28 (27 and 29 by CI)

table 73005 "XWC Blob"
{
    TableType = Temporary;

    fields
    {
        field(1; K; Integer) { }
        field(2; B; Blob) { }
    }
    keys
    {
        key(PK; K) { }
    }
}

// Each test builds one document and calls it 14 ways:
// c1 Doc.WriteTo(Text), c2-c4 the same with PreserveWhitespace true, false and never set, c5 Doc.WriteTo(OutStream),
// c6 and c7 with options true and false, c8-c9 root to Text and with options, c10 root to OutStream,
// c11 and c12 the document as XmlNode, c13 and c14 the result used.
codeunit 73003 "XWC Invalid Chars"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Doc: XmlDocument;
        Root: XmlElement;
        Blob: Record "XWC Blob";
        OutS: OutStream;
        Got: Text;

    local procedure Bad(Code: Integer): Text
    var
        T: Text;
    begin
        T := 'x';
        T[1] := Code;
        exit(T);
    end;

    local procedure Build(Decl: Text; Place: Integer; V: Text)
    var
        E: XmlElement;
    begin
        Clear(Doc);
        Clear(Root);
        case Decl of
            'N', 'SD':
                begin
                    Doc := XmlDocument.Create();
                    Root := XmlElement.Create('a');
                    if Place = 9 then
                        Root := XmlElement.Create('a', 'u' + V);
                    Doc.Add(Root);
                    if Decl = 'SD' then
                        Doc.SetDeclaration(XmlDeclaration.Create('1.0', 'utf-8', 'yes'));
                end;
            'U8':
                Read('<?xml version="1.0" encoding="utf-8"?><a/>', Place, V);
            'NE':
                Read('<?xml version="1.0"?><a/>', Place, V);
            'U16':
                Read('<?xml version="1.0" encoding="utf-16"?><a/>', Place, V);
        end;
        case Place of
            1:
                Root.Add(XmlText.Create(V));
            2:
                begin
                    Root.Add(XmlText.Create(V));
                    Root.Add(XmlElement.Create('b'));
                end;
            3:
                begin
                    Root.Add(XmlElement.Create('b'));
                    Root.Add(XmlText.Create(V));
                end;
            4:
                begin
                    E := XmlElement.Create('b');
                    E.Add(XmlText.Create(V));
                    Root.Add(E);
                end;
            5:
                Root.Add(XmlComment.Create(V));
            6:
                Root.Add(XmlCData.Create(V));
            7:
                Root.Add(XmlProcessingInstruction.Create('p', V));
            8:
                Root.SetAttribute('k', V);
            10:
                begin
                    Root.SetAttribute('k', 'v');
                    Root.Add(XmlText.Create(V));
                end;
            11:
                begin
                    Doc.AddFirst(XmlComment.Create('ok'));
                    Root.Add(XmlText.Create(V));
                end;
            12:
                Doc.Add(XmlComment.Create(V));
            13:
                begin
                    E := XmlElement.Create('b', 'urn:x');
                    E.Add(XmlText.Create(V));
                    Root.Add(E);
                end;
        end;
    end;

    local procedure Read(Source: Text; Place: Integer; V: Text)
    begin
        XmlDocument.ReadFrom(Source, Doc);
        Doc.GetRoot(Root);
        if Place = 9 then begin
            Root := XmlElement.Create('a', 'u' + V);
            Doc.RemoveNodes();
            Doc.Add(Root);
        end;
    end;

    local procedure Cell(i: Integer): Text
    var
        Ok: Boolean;
    begin
        Got := 'KEEP';
        Clear(Blob);
        Blob.B.CreateOutStream(OutS);
        ClearLastError();
        Ok := TryCall(i);
        if i in [5, 6, 7, 10, 12, 14] then
            exit(Outcome(Ok) + '{' + BlobText() + '}');
        exit(Outcome(Ok) + '[' + Got + ']');
    end;

    local procedure Outcome(Ok: Boolean): Text
    begin
        if Ok then
            exit('ok');
        if GetLastErrorText() = 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.' then
            exit('ARG/' + GetLastErrorCode());
        exit('ERR(' + GetLastErrorCode() + ':' + GetLastErrorText() + ')');
    end;

    [TryFunction]
    local procedure TryCall(i: Integer)
    var
        Pw: XmlWriteOptions;
        NoPw: XmlWriteOptions;
        Unset: XmlWriteOptions;
        N: XmlNode;
    begin
        Pw.PreserveWhitespace(true);
        NoPw.PreserveWhitespace(false);
        N := Doc.AsXmlNode();
        case i of
            1:
                Doc.WriteTo(Got);
            2:
                Doc.WriteTo(Pw, Got);
            3:
                Doc.WriteTo(NoPw, Got);
            4:
                Doc.WriteTo(Unset, Got);
            5:
                Doc.WriteTo(OutS);
            6:
                Doc.WriteTo(Pw, OutS);
            7:
                Doc.WriteTo(NoPw, OutS);
            8:
                Root.WriteTo(Got);
            9:
                Root.WriteTo(Pw, Got);
            10:
                Root.WriteTo(OutS);
            11:
                N.WriteTo(Got);
            12:
                N.WriteTo(OutS);
            13:
                if Doc.WriteTo(Got) then
                    Got := 'TRUE:' + Got
                else
                    Got := 'FALSE:' + Got;
            14:
                if not Doc.WriteTo(OutS) then
                    Error('returned false');
        end;
    end;

    // The stream bytes: printable ASCII as itself, every other byte as ~HH.
    local procedure BlobText(): Text
    var
        InS: InStream;
        B: Byte;
        R: Text;
        One: Text;
    begin
        Blob.B.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.Read(B);
            if (B >= 32) and (B <= 126) then begin
                One := 'x';
                One[1] := B;
                R += One;
            end else
                R += Hex2(B);
        end;
        exit(R);
    end;

    local procedure Hex2(Code: Integer): Text
    var
        Hex: Text;
    begin
        Hex := '0123456789ABCDEF';
        exit('~' + CopyStr(Hex, (Code div 16) + 1, 1) + CopyStr(Hex, (Code mod 16) + 1, 1));
    end;

    // What BlobText gives for the characters of Value, as UTF-8 or UTF-16 little endian.
    local procedure Bytes(Value: Text; Wide: Boolean): Text
    var
        R: Text;
        i: Integer;
        Code: Integer;
    begin
        for i := 1 to StrLen(Value) do begin
            Code := Value[i];
            if (Code >= 32) and (Code <= 126) then
                R += CopyStr(Value, i, 1)
            else
                R += Hex2(Code);
            if Wide then
                R += '~00';
        end;
        exit(R);
    end;

    local procedure CrLf(): Text
    var
        T: Text;
    begin
        T := 'xx';
        T[1] := 13;
        T[2] := 10;
        exit(T);
    end;

    // Indented and RootContent: what reaches the stream before the bad value, '|' for CR LF.
    // A document whose declaration names an encoding keeps only the declaration (Indented is '').
    local procedure Want(Decl: Text; Indented: Text; RootContent: Text; RootFails: Boolean): Text
    var
        Head: Text;
        Bom: Text;
        Wide: Boolean;
        Indent: Text;
        Compact: Text;
        RootCell: Text;
        Refused: Text;
        RootText: Text;
        R: Text;
    begin
        Bom := '~EF~BB~BF';
        Head := '<?xml version="1.0" encoding="utf-8"?>';
        if Decl = 'SD' then
            Head := '<?xml version="1.0" encoding="utf-8" standalone="yes"?>';
        if Decl = 'U16' then begin
            Head := '<?xml version="1.0" encoding="utf-16"?>';
            Bom := '~FF~FE';
            Wide := true;
        end;
        Indent := Bom + Bytes(Head + CrLf() + Indented.Replace('|', CrLf()), Wide);
        Compact := Bom + Bytes(Head + Indented.Replace('|  ', '').Replace('|', ''), Wide);
        RootCell := '{~EF~BB~BF' + Bytes(RootContent.Replace('|', CrLf()), false) + '}';
        if RootFails then
            RootCell := 'ARG/Argument' + RootCell
        else
            RootCell := 'ok' + RootCell;
        Refused := 'ARG/Argument[KEEP]';
        R := ' c1=' + Refused + ' c2=' + Refused + ' c3=' + Refused + ' c4=' + Refused;
        R += ' c5=ARG/Argument{' + Indent + '} c6=ARG/Argument{' + Compact + '} c7=ARG/Argument{' + Compact + '}';
        // A root without the bad value (it sits after the root) is written to Text too.
        RootText := Refused;
        if not RootFails then
            RootText := 'ok[' + RootContent + ']';
        R += ' c8=' + RootText + ' c9=' + RootText + ' c10=' + RootCell + ' c11=' + Refused;
        R += ' c12=ARG/Argument{' + Indent + '} c13=ok[FALSE:KEEP] c14=ERR(Dialog:returned false){' + Indent + '}';
        exit(R);
    end;

    local procedure Check(Decl: Text; Place: Integer; Code: Integer; Expected: Text)
    var
        R: Text;
        i: Integer;
    begin
        Build(Decl, Place, Bad(Code));
        for i := 1 to 14 do
            R += ' c' + Format(i) + '=' + Cell(i);
        if R <> Expected then
            Error('got%1 expected%2', R, Expected);
    end;

    local procedure Content(Decl: Text; Place: Integer; Code: Integer; Written: Text)
    begin
        Check(Decl, Place, Code, Want(Decl, Written, Written, true));
    end;

    local procedure DeclOnly(Decl: Text; Place: Integer; Code: Integer; RootContent: Text)
    begin
        Check(Decl, Place, Code, Want(Decl, '', RootContent, true));
    end;

    [Test]
    procedure NoDecl_Text() begin Content('N', 1, 1, '<a>'); end;

    [Test]
    procedure NoDecl_TextThenElement() begin Content('N', 2, 1, '<a>'); end;

    [Test]
    procedure NoDecl_ElementThenText() begin Content('N', 3, 1, '<a>|  <b />'); end;

    [Test]
    procedure NoDecl_ChildText() begin Content('N', 4, 1, '<a>|  <b>'); end;

    [Test]
    procedure NoDecl_Comment() begin Content('N', 5, 1, '<a>|  <!--'); end;

    [Test]
    procedure NoDecl_CData() begin Content('N', 6, 1, '<a><![CDATA['); end;

    [Test]
    procedure NoDecl_ProcessingInstruction() begin Content('N', 7, 1, '<a>|  <?p '); end;

    [Test]
    procedure NoDecl_Attribute() begin Content('N', 8, 1, '<a k="'); end;

    [Test]
    procedure NoDecl_NamespaceUri() begin Content('N', 9, 1, '<a xmlns="'); end;

    [Test]
    procedure NoDecl_AttributeAndText() begin Content('N', 10, 1, '<a k="v">'); end;

    [Test]
    procedure NoDecl_CommentBeforeRoot() begin Check('N', 11, 1, Want('N', '<!--ok-->|<a>', '<a>', true)); end;

    [Test]
    procedure NoDecl_CommentAfterRoot() begin Check('N', 12, 1, Want('N', '<a />|<!--', '<a />', false)); end;

    [Test]
    procedure NoDecl_PrefixedChild() begin Content('N', 13, 1, '<a>|  <b xmlns="urn:x">'); end;

    [Test]
    procedure NoDecl_VerticalTab() begin Content('N', 2, 11, '<a>'); end;

    [Test]
    procedure NoDecl_Noncharacter() begin Content('N', 2, 65534, '<a>'); end;

    [Test]
    procedure Utf8_Text() begin DeclOnly('U8', 1, 1, '<a>'); end;

    [Test]
    procedure Utf8_TextThenElement() begin DeclOnly('U8', 2, 1, '<a>'); end;

    [Test]
    procedure Utf8_ElementThenText() begin DeclOnly('U8', 3, 1, '<a>|  <b />'); end;

    [Test]
    procedure Utf8_ChildText() begin DeclOnly('U8', 4, 1, '<a>|  <b>'); end;

    [Test]
    procedure Utf8_Comment() begin DeclOnly('U8', 5, 1, '<a>|  <!--'); end;

    [Test]
    procedure Utf8_CData() begin DeclOnly('U8', 6, 1, '<a><![CDATA['); end;

    [Test]
    procedure Utf8_ProcessingInstruction() begin DeclOnly('U8', 7, 1, '<a>|  <?p '); end;

    [Test]
    procedure Utf8_Attribute() begin DeclOnly('U8', 8, 1, '<a k="'); end;

    [Test]
    procedure Utf8_NamespaceUri() begin DeclOnly('U8', 9, 1, '<a xmlns="'); end;

    [Test]
    procedure Utf8_AttributeAndText() begin DeclOnly('U8', 10, 1, '<a k="v">'); end;

    [Test]
    procedure Utf8_CommentBeforeRoot() begin DeclOnly('U8', 11, 1, '<a>'); end;

    [Test]
    procedure Utf8_CommentAfterRoot() begin Check('U8', 12, 1, Want('U8', '', '<a />', false)); end;

    [Test]
    procedure Utf8_PrefixedChild() begin DeclOnly('U8', 13, 1, '<a>|  <b xmlns="urn:x">'); end;

    [Test]
    procedure Utf8_VerticalTab() begin DeclOnly('U8', 1, 11, '<a>'); end;

    [Test]
    procedure Utf8_Noncharacter() begin DeclOnly('U8', 1, 65534, '<a>'); end;

    [Test]
    procedure NoEncoding_Text() begin Content('NE', 1, 1, '<a>'); end;

    [Test]
    procedure NoEncoding_TextThenElement() begin Content('NE', 2, 1, '<a>'); end;

    [Test]
    procedure NoEncoding_ChildText() begin Content('NE', 4, 1, '<a>|  <b>'); end;

    [Test]
    procedure NoEncoding_Comment() begin Content('NE', 5, 1, '<a>|  <!--'); end;

    [Test]
    procedure NoEncoding_Attribute() begin Content('NE', 8, 1, '<a k="'); end;

    [Test]
    procedure NoEncoding_NamespaceUri() begin Content('NE', 9, 1, '<a xmlns="'); end;

    [Test]
    procedure Utf16_Text() begin DeclOnly('U16', 1, 1, '<a>'); end;

    [Test]
    procedure Utf16_TextThenElement() begin DeclOnly('U16', 2, 1, '<a>'); end;

    [Test]
    procedure Utf16_Attribute() begin DeclOnly('U16', 8, 1, '<a k="'); end;

    [Test]
    procedure SetDeclaration_Text() begin DeclOnly('SD', 1, 1, '<a>'); end;

    [Test]
    procedure SetDeclaration_TextThenElement() begin DeclOnly('SD', 2, 1, '<a>'); end;

    [Test]
    procedure SetDeclaration_Attribute() begin DeclOnly('SD', 8, 1, '<a k="'); end;
}
