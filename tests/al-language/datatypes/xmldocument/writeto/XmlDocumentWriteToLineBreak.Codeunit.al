// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-method
// Scope: in-scope
// Fixtures used: shared Assert (60021); self-contained codeunit 79995
//
// Pins the line break between the XML declaration and a document that has a text node first (white space read by
// ReadFrom, or a text added by AL):
//  - the indented form (no XmlWriteOptions, or PreserveWhitespace true and then false on one value) writes a line break
//    after the document's own declaration, and then the text;
//  - the unindented form (PreserveWhitespace(true), or false on a new value) writes the declaration and then the text;
//  - with no declaration, or one read without an encoding, the writer's own declaration gets no added line break.
// A declaration moved from another read document, and a read one whose Encoding AL sets to another name, follow the
// same rule by the encoding they then have.
// Probe: measured on BC 28.5.
//
// Notation: @ utf-8 declaration, # declaration without encoding, $ utf-16 declaration, = utf-8 declaration as
// XmlDeclaration.Create writes it; | CR LF, ^ LF, % CR, ~ TAB.
// Result: W no options; K PreserveWhitespace(true); F false on a new value; I true then false. SK and SI are K and I
// written to an OutStream (without the byte order mark), S is WriteTo(OutStream) without options.

codeunit 79995 "LT Xml WriteTo Line Break"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Read_NoLineBreak()
    begin
        Check('@<a/>', 'W=@|<a />;K=@<a />;F=@<a />;I=@|<a />;');
    end;

    [Test]
    procedure Read_CrLf()
    begin
        Check('@|<a/>', 'W=@||<a />;K=@|<a />;F=@|<a />;I=@||<a />;');
    end;

    [Test]
    procedure Read_TwoLf()
    begin
        Check('@^^<a/>', 'W=@|||<a />;K=@||<a />;F=@||<a />;I=@|||<a />;');
    end;

    [Test]
    procedure Read_Space()
    begin
        Check('@ <a/>', 'W=@| <a />;K=@ <a />;F=@ <a />;I=@| <a />;');
    end;

    [Test]
    procedure Read_Tab()
    begin
        Check('@~<a/>', 'W=@|~<a />;K=@~<a />;F=@~<a />;I=@|~<a />;');
    end;

    [Test]
    procedure Read_CommentAfterLineBreak()
    begin
        Check('@|<!--c-->|<a/>', 'W=@||<!--c-->|<a />;K=@|<!--c-->|<a />;F=@|<!--c-->|<a />;I=@||<!--c-->|<a />;');
    end;

    [Test]
    procedure Read_CommentFirst()
    begin
        Check('@<!--c-->|<a/>', 'W=@|<!--c-->|<a />;K=@<!--c-->|<a />;F=@<!--c-->|<a />;I=@|<!--c-->|<a />;');
    end;

    [Test]
    procedure Read_ProcessingInstructionAfterLineBreak()
    begin
        Check('@|<?p q?>|<a/>', 'W=@||<?p q?>|<a />;K=@|<?p q?>|<a />;F=@|<?p q?>|<a />;I=@||<?p q?>|<a />;');
    end;

    [Test]
    procedure Read_IndentedRoot()
    begin
        Check('@|<a>|  <b>x</b>|</a>', 'W=@||<a>|  <b>x</b>|</a>;K=@|<a>|  <b>x</b>|</a>;F=@|<a>|  <b>x</b>|</a>;I=@||<a>|  <b>x</b>|</a>;');
    end;

    [Test]
    procedure Read_Utf16Declaration()
    begin
        Check('$|<a/>', 'W=$||<a />;K=$|<a />;F=$|<a />;I=$||<a />;');
    end;

    [Test]
    procedure Read_DeclarationWithoutEncoding()
    begin
        Check('#|<a/>', 'W=$|<a />;K=$|<a />;F=$|<a />;I=$|<a />;');
    end;

    [Test]
    procedure Read_NoDeclaration()
    begin
        Check('|<a/>', 'W=$|<a />;K=$|<a />;F=$|<a />;I=$|<a />;');
    end;

    [Test]
    procedure ReadOptionsAndStream_CrLf()
    var
        TempBlob: Codeunit "Temp Blob";
        Doc: XmlDocument;
        ReadOptions: XmlReadOptions;
        InS: InStream;
        OutS: OutStream;
    begin
        ReadOptions.PreserveWhitespace(true);
        Assert.IsTrue(XmlDocument.ReadFrom(Source('@|<a/>'), ReadOptions, Doc), 'text, preserve');
        Assert.AreEqual('W=@||<a />;K=@|<a />;F=@|<a />;I=@||<a />;', TextForms(Doc), 'text, preserve');

        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Source('@|<a/>'));
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        Assert.IsTrue(XmlDocument.ReadFrom(InS, Doc), 'stream');
        Assert.AreEqual('W=@||<a />;K=@|<a />;F=@|<a />;I=@||<a />;', TextForms(Doc), 'stream');
    end;

    [Test]
    procedure OutStream_CrLf()
    var
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom(Source('@|<a/>'), Doc);
        Assert.AreEqual('S=@||<a />;SK=@|<a />;SI=@||<a />;', StreamForms(Doc), 'CR LF');
    end;

    [Test]
    procedure OutStream_Space()
    var
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom(Source('@ <a/>'), Doc);
        Assert.AreEqual('S=@| <a />;SK=@ <a />;SI=@| <a />;', StreamForms(Doc), 'space');
    end;

    [Test]
    procedure NodeWriteTo_Space()
    var
        Doc: XmlDocument;
        Node: XmlNode;
        Written: Text;
    begin
        XmlDocument.ReadFrom(Source('@ <a/>'), Doc);
        Node := Doc.AsXmlNode();
        Node.WriteTo(Written);
        Assert.AreEqual('@| <a />', Show(Written), 'XmlNode.WriteTo');
    end;

    [Test]
    procedure Built_ExplicitDeclaration()
    var
        Doc: XmlDocument;
    begin
        NewDoc('utf-8', Char(10), Doc);
        Assert.AreEqual('W==||<a />;K==|<a />;F==|<a />;I==||<a />;', TextForms(Doc), 'LF');
        NewDoc('utf-8', Char(13), Doc);
        Assert.AreEqual('W==||<a />;K==|<a />;F==|<a />;I==||<a />;', TextForms(Doc), 'CR');
        NewDoc('utf-8', ' ', Doc);
        Assert.AreEqual('W==| <a />;K== <a />;F== <a />;I==| <a />;', TextForms(Doc), 'space');
        NewDoc('utf-8', '', Doc);
        Assert.AreEqual('W==|<a />;K==<a />;F==<a />;I==|<a />;', TextForms(Doc), 'empty text');
    end;

    [Test]
    procedure Built_ExplicitDeclaration_OtherEncodings()
    var
        Doc: XmlDocument;
        Written: Text;
    begin
        NewDoc('utf-16', Char(10), Doc);
        Doc.WriteTo(Written);
        Assert.AreEqual('<?xml version="1.0" encoding="utf-16" standalone=""?>||<a />', Show(Written), 'utf-16');
        NewDoc('', Char(10), Doc);
        Doc.WriteTo(Written);
        Assert.AreEqual('<?xml version="1.0" encoding="" standalone=""?>||<a />', Show(Written), 'empty encoding');
    end;

    [Test]
    procedure Built_NoDeclaration()
    var
        Doc: XmlDocument;
    begin
        Doc := XmlDocument.Create();
        Doc.Add(XmlText.Create(Char(10)));
        Doc.Add(XmlElement.Create('a'));
        Assert.AreEqual('W=$|<a />;K=$|<a />;F=$|<a />;I=$|<a />;', TextForms(Doc), 'no declaration');
    end;

    [Test]
    procedure Built_TextAddedToReadDocument()
    var
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom(Source('@<a/>'), Doc);
        Doc.AddFirst(XmlText.Create(Char(13) + Char(10)));
        Assert.AreEqual('W=@||<a />;K=@|<a />;F=@|<a />;I=@||<a />;', TextForms(Doc), 'AddFirst');
    end;

    [Test]
    procedure DocumentAsContent_CrLfSpace()
    var
        Doc: XmlDocument;
        Holder: XmlElement;
        Nodes: XmlNodeList;
    begin
        XmlDocument.ReadFrom(Source('@ <a/>'), Doc);
        Assert.IsTrue(Doc.SelectNodes('/', Nodes), 'select');
        Holder := XmlElement.Create('p', '', Nodes);
        Assert.AreEqual(Source('@| <a />'), Holder.InnerText(), 'the document in a node list is written indented');
    end;

    // A declaration taken from another read document and given to SetDeclaration counts as the document's own when it
    // was read with an encoding.
    [Test]
    procedure Moved_Lf()
    begin
        Assert.AreEqual('W=$||<a />;K=$|<a />;', Moved('@^<a/>', '$<b/>'), 'into utf-8');
        Assert.AreEqual('W=$||<a />;K=$|<a />;', Moved('#^<a/>', '$<b/>'), 'into no encoding');
    end;

    [Test]
    procedure Moved_Space()
    begin
        Assert.AreEqual('W=$| <a />;K=$ <a />;', Moved('@ <a/>', '$<b/>'), 'into utf-8');
        Assert.AreEqual('W=$| <a />;K=$ <a />;', Moved('# <a/>', '$<b/>'), 'into no encoding');
    end;

    [Test]
    procedure Moved_IntoNoDeclaration()
    begin
        Assert.AreEqual('W=$||<a />;K=$|<a />;', Moved('^<a/>', '$<b/>'), 'LF');
        Assert.AreEqual('W=$| <a />;K=$ <a />;', Moved(' <a/>', '$<b/>'), 'space');
    end;

    [Test]
    procedure Moved_WithoutEncoding()
    begin
        Assert.AreEqual('W=$|<a />;K=$|<a />;', Moved('@^<a/>', '#<b/>'), 'LF');
        Assert.AreEqual('W=$ <a />;K=$ <a />;', Moved('@ <a/>', '#<b/>'), 'space');
        Assert.AreEqual('W=$ <a />;K=$ <a />;', Moved(' <a/>', '#<b/>'), 'no declaration');
    end;

    [Test]
    procedure Moved_ThenEncodingAdded()
    var
        Doc: XmlDocument;
    begin
        MoveInto(Doc, '@^<a/>', '#<b/>');
        SetEncoding(Doc, 'utf-16');
        Assert.AreEqual('W=$||<a />;K=$|<a />;', TwoForms(Doc), 'LF');
        MoveInto(Doc, '@ <a/>', '#<b/>');
        SetEncoding(Doc, 'utf-16');
        Assert.AreEqual('W=$| <a />;K=$ <a />;', TwoForms(Doc), 'space');
    end;

    [Test]
    procedure Changed_Utf16()
    var
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom(Source('@^<a/>'), Doc);
        SetEncoding(Doc, 'utf-16');
        Assert.AreEqual('W=$||<a />;K=$|<a />;', TwoForms(Doc), 'LF');
        XmlDocument.ReadFrom(Source('@ <a/>'), Doc);
        SetEncoding(Doc, 'utf-16');
        Assert.AreEqual('W=$| <a />;K=$ <a />;', TwoForms(Doc), 'space');
    end;

    [Test]
    procedure Changed_AddedEncoding()
    var
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom(Source('#^<a/>'), Doc);
        SetEncoding(Doc, 'utf-8');
        Assert.AreEqual('W=@||<a />;K=@|<a />;', TwoForms(Doc), 'LF');
        XmlDocument.ReadFrom(Source('# <a/>'), Doc);
        SetEncoding(Doc, 'utf-8');
        Assert.AreEqual('W=@| <a />;K=@ <a />;', TwoForms(Doc), 'space');
    end;

    // A leading line feed that AL wrote itself, under a declaration read with an encoding.
    [Test]
    procedure AddedLf_TextValueSet()
    var
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom(Source('@ <a/>'), Doc);
        SetFirstText(Doc, Char(10));
        Assert.AreEqual('W=@||<a />;K=@|<a />;', TwoForms(Doc), 'space to LF');
        XmlDocument.ReadFrom(Source('@|<a/>'), Doc);
        SetFirstText(Doc, Char(10));
        Assert.AreEqual('W=@||<a />;K=@|<a />;', TwoForms(Doc), 'CR LF to LF');
    end;

    [Test]
    procedure AddedLf_ThenEncodingChanged()
    var
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom(Source('@ <a/>'), Doc);
        SetFirstText(Doc, Char(10));
        SetEncoding(Doc, 'utf-16');
        Assert.AreEqual('W=$||<a />;K=$|<a />;', TwoForms(Doc), 'LF');
    end;

    [Test]
    procedure AddedLf_AfterRootRemoved()
    var
        Doc: XmlDocument;
        Root: XmlElement;
    begin
        XmlDocument.ReadFrom(Source('@<a/>'), Doc);
        Doc.GetRoot(Root);
        Root.Remove();
        Doc.Add(XmlText.Create(Char(10)));
        Doc.Add(XmlElement.Create('a'));
        Assert.AreEqual('W=@||<a />;K=@|<a />;', TwoForms(Doc), 'LF');
    end;

    [Test]
    procedure AddedLf_NewDocumentReadDeclaration()
    var
        Doc: XmlDocument;
        Other: XmlDocument;
        Declaration: XmlDeclaration;
    begin
        XmlDocument.ReadFrom(Source('@<b/>'), Other);
        Assert.IsTrue(Other.GetDeclaration(Declaration), 'declaration');
        Doc := XmlDocument.Create();
        Assert.IsTrue(Doc.SetDeclaration(Declaration), 'SetDeclaration');
        Doc.Add(XmlText.Create(Char(10)));
        Doc.Add(XmlElement.Create('a'));
        Assert.AreEqual('W=@||<a />;K=@|<a />;', TwoForms(Doc), 'LF');
    end;

    [Test]
    procedure AddedLf_CommentBeforeItRemoved()
    var
        Doc: XmlDocument;
        Nodes: XmlNodeList;
        Node: XmlNode;
    begin
        XmlDocument.ReadFrom(Source('@<!--c-->^<a/>'), Doc);
        Nodes := Doc.GetChildNodes();
        Assert.IsTrue(Nodes.Get(1, Node), 'comment');
        Node.Remove();
        Assert.AreEqual('W=@||<a />;K=@|<a />;', TwoForms(Doc), 'LF');
    end;

    // A version, encoding or standalone value with U+0001 is written as it is (shown as {1}).

    [Test]
    procedure DisallowedValue_Set_Version()
    var
        Spaced: XmlDocument;
        LineFeed: XmlDocument;
    begin
        XmlDocument.ReadFrom(Source('@ <a/>'), Spaced);
        XmlDocument.ReadFrom(Source('@^<a/>'), LineFeed);
        Spaced.SetDeclaration(XmlDeclaration.Create('1.0' + Char(1), 'utf-8', ''));
        LineFeed.SetDeclaration(XmlDeclaration.Create('1.0' + Char(1), 'utf-8', ''));
        Assert.AreEqual('<?xml version="1.0{1}" encoding="utf-8" standalone=""?>| <a />', Marked(Spaced, false), 'indented');
        Assert.AreEqual('<?xml version="1.0{1}" encoding="utf-8" standalone=""?>|<a />', Marked(LineFeed, true), 'unindented');
    end;

    [Test]
    procedure DisallowedValue_Set_Encoding()
    var
        Spaced: XmlDocument;
        LineFeed: XmlDocument;
    begin
        XmlDocument.ReadFrom(Source('@ <a/>'), Spaced);
        XmlDocument.ReadFrom(Source('@^<a/>'), LineFeed);
        Spaced.SetDeclaration(XmlDeclaration.Create('1.0', 'utf-8' + Char(1), ''));
        LineFeed.SetDeclaration(XmlDeclaration.Create('1.0', 'utf-8' + Char(1), ''));
        Assert.AreEqual('<?xml version="1.0" encoding="utf-8{1}" standalone=""?>| <a />', Marked(Spaced, false), 'indented');
        Assert.AreEqual('<?xml version="1.0" encoding="utf-8{1}" standalone=""?>|<a />', Marked(LineFeed, true), 'unindented');
    end;

    [Test]
    procedure DisallowedValue_Set_Standalone()
    var
        Spaced: XmlDocument;
        LineFeed: XmlDocument;
    begin
        XmlDocument.ReadFrom(Source('@ <a/>'), Spaced);
        XmlDocument.ReadFrom(Source('@^<a/>'), LineFeed);
        Spaced.SetDeclaration(XmlDeclaration.Create('1.0', 'utf-8', Char(1)));
        LineFeed.SetDeclaration(XmlDeclaration.Create('1.0', 'utf-8', Char(1)));
        Assert.AreEqual('<?xml version="1.0" encoding="utf-8" standalone="{1}"?>| <a />', Marked(Spaced, false), 'indented');
        Assert.AreEqual('<?xml version="1.0" encoding="utf-8" standalone="{1}"?>|<a />', Marked(LineFeed, true), 'unindented');
    end;

    [Test]
    procedure DisallowedValue_Changed_Version()
    var
        Spaced: XmlDocument;
        LineFeed: XmlDocument;
        Declaration: XmlDeclaration;
    begin
        XmlDocument.ReadFrom(Source('@ <a/>'), Spaced);
        XmlDocument.ReadFrom(Source('@^<a/>'), LineFeed);
        Spaced.GetDeclaration(Declaration);
        Declaration.Version('1.0' + Char(1));
        LineFeed.GetDeclaration(Declaration);
        Declaration.Version('1.0' + Char(1));
        Assert.AreEqual('<?xml version="1.0{1}" encoding="utf-8"?>| <a />', Marked(Spaced, false), 'indented');
        Assert.AreEqual('<?xml version="1.0{1}" encoding="utf-8"?>|<a />', Marked(LineFeed, true), 'unindented');
    end;

    [Test]
    procedure DisallowedValue_Changed_Encoding()
    var
        Spaced: XmlDocument;
        LineFeed: XmlDocument;
        Declaration: XmlDeclaration;
    begin
        XmlDocument.ReadFrom(Source('@ <a/>'), Spaced);
        XmlDocument.ReadFrom(Source('@^<a/>'), LineFeed);
        Spaced.GetDeclaration(Declaration);
        Declaration.Encoding('utf-8' + Char(1));
        LineFeed.GetDeclaration(Declaration);
        Declaration.Encoding('utf-8' + Char(1));
        Assert.AreEqual('<?xml version="1.0" encoding="utf-8{1}"?>| <a />', Marked(Spaced, false), 'indented');
        Assert.AreEqual('<?xml version="1.0" encoding="utf-8{1}"?>|<a />', Marked(LineFeed, true), 'unindented');
    end;

    [Test]
    procedure DisallowedValue_Changed_Standalone()
    var
        Spaced: XmlDocument;
        LineFeed: XmlDocument;
        Declaration: XmlDeclaration;
    begin
        XmlDocument.ReadFrom(Source('@ <a/>'), Spaced);
        XmlDocument.ReadFrom(Source('@^<a/>'), LineFeed);
        Spaced.GetDeclaration(Declaration);
        Declaration.Standalone(Char(1));
        LineFeed.GetDeclaration(Declaration);
        Declaration.Standalone(Char(1));
        Assert.AreEqual('<?xml version="1.0" encoding="utf-8" standalone="{1}"?>| <a />', Marked(Spaced, false), 'indented');
        Assert.AreEqual('<?xml version="1.0" encoding="utf-8" standalone="{1}"?>|<a />', Marked(LineFeed, true), 'unindented');
    end;

    [Test]
    procedure DisallowedValue_OutStream_Standalone()
    var
        Doc: XmlDocument;
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        XmlDocument.ReadFrom(Source('@ <a/>'), Doc);
        Doc.SetDeclaration(XmlDeclaration.Create('1.0', 'utf-8', Char(1)));
        TempBlob.CreateOutStream(OutS);
        Doc.WriteTo(OutS);
        Assert.AreEqual(
            '<?xml version="1.0" encoding="utf-8" standalone="{1}"?>| <a />',
            Bytes(TempBlob).Replace(Char(1), '{1}'), 'stream');
    end;

    // WriteTo without options, or with PreserveWhitespace(true); U+0001 shown as {1}.
    local procedure Marked(Doc: XmlDocument; KeepWhitespace: Boolean): Text
    var
        Options: XmlWriteOptions;
        Written: Text;
    begin
        if KeepWhitespace then begin
            Options.PreserveWhitespace(true);
            Doc.WriteTo(Options, Written);
        end else
            Doc.WriteTo(Written);
        exit(Show(Written).Replace(Char(1), '{1}'));
    end;

    local procedure SetFirstText(var Doc: XmlDocument; NewValue: Text)
    var
        Nodes: XmlNodeList;
        Node: XmlNode;
        First: XmlText;
    begin
        Nodes := Doc.GetChildNodes();
        Assert.IsTrue(Nodes.Get(1, Node), 'first node');
        First := Node.AsXmlText();
        First.Value(NewValue);
    end;

    local procedure Moved(Target: Text; Origin: Text): Text
    var
        Doc: XmlDocument;
    begin
        MoveInto(Doc, Target, Origin);
        exit(TwoForms(Doc));
    end;

    local procedure MoveInto(var Doc: XmlDocument; Target: Text; Origin: Text)
    var
        Other: XmlDocument;
        Declaration: XmlDeclaration;
    begin
        XmlDocument.ReadFrom(Source(Target), Doc);
        XmlDocument.ReadFrom(Source(Origin), Other);
        Assert.IsTrue(Other.GetDeclaration(Declaration), 'declaration of the origin');
        Assert.IsTrue(Doc.SetDeclaration(Declaration), 'SetDeclaration');
    end;

    local procedure SetEncoding(var Doc: XmlDocument; Encoding: Text)
    var
        Declaration: XmlDeclaration;
    begin
        Assert.IsTrue(Doc.GetDeclaration(Declaration), 'declaration');
        Declaration.Encoding(Encoding);
    end;

    // W and K only.
    local procedure TwoForms(Doc: XmlDocument): Text
    var
        Keep: XmlWriteOptions;
        Written: Text;
        Result: Text;
    begin
        Keep.PreserveWhitespace(true);
        Doc.WriteTo(Written);
        Result := 'W=' + Show(Written) + ';';
        Doc.WriteTo(Keep, Written);
        Result += 'K=' + Show(Written) + ';';
        exit(Result);
    end;

    local procedure Check(Code: Text; Expected: Text)
    var
        Doc: XmlDocument;
    begin
        Assert.IsTrue(XmlDocument.ReadFrom(Source(Code), Doc), Code);
        Assert.AreEqual(Expected, TextForms(Doc), Code);
    end;

    local procedure NewDoc(Encoding: Text; First: Text; var Doc: XmlDocument)
    begin
        Doc := XmlDocument.Create();
        Doc.SetDeclaration(XmlDeclaration.Create('1.0', Encoding, ''));
        Doc.Add(XmlText.Create(First));
        Doc.Add(XmlElement.Create('a'));
    end;

    local procedure Char(Code: Integer): Text
    var
        C: Text[1];
    begin
        C[1] := Code;
        exit(C);
    end;

    local procedure Source(Code: Text): Text
    begin
        Code := Code.Replace('@', '<?xml version="1.0" encoding="utf-8"?>');
        Code := Code.Replace('#', '<?xml version="1.0"?>');
        Code := Code.Replace('$', '<?xml version="1.0" encoding="utf-16"?>');
        Code := Code.Replace('|', Char(13) + Char(10));
        Code := Code.Replace('^', Char(10));
        Code := Code.Replace('~', Char(9));
        exit(Code);
    end;

    local procedure Show(Value: Text): Text
    begin
        Value := Value.Replace('<?xml version="1.0" encoding="utf-8"?>', '@');
        Value := Value.Replace('<?xml version="1.0" encoding="utf-16"?>', '$');
        Value := Value.Replace('<?xml version="1.0" encoding="utf-8" standalone=""?>', '=');
        Value := Value.Replace(Char(13) + Char(10), '|');
        Value := Value.Replace(Char(10), '^');
        Value := Value.Replace(Char(13), '%');
        Value := Value.Replace(Char(9), '~');
        exit(Value);
    end;

    local procedure TextForms(Doc: XmlDocument): Text
    var
        Keep: XmlWriteOptions;
        FreshFalse: XmlWriteOptions;
        Again: XmlWriteOptions;
        Written: Text;
        Result: Text;
    begin
        Keep.PreserveWhitespace(true);
        FreshFalse.PreserveWhitespace(false);
        Again.PreserveWhitespace(true);
        Again.PreserveWhitespace(false);
        Doc.WriteTo(Written);
        Result := 'W=' + Show(Written) + ';';
        Doc.WriteTo(Keep, Written);
        Result += 'K=' + Show(Written) + ';';
        Doc.WriteTo(FreshFalse, Written);
        Result += 'F=' + Show(Written) + ';';
        Doc.WriteTo(Again, Written);
        Result += 'I=' + Show(Written) + ';';
        exit(Result);
    end;

    local procedure StreamForms(Doc: XmlDocument): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Keep: XmlWriteOptions;
        Again: XmlWriteOptions;
        OutS: OutStream;
        Result: Text;
    begin
        Keep.PreserveWhitespace(true);
        Again.PreserveWhitespace(true);
        Again.PreserveWhitespace(false);
        TempBlob.CreateOutStream(OutS);
        Doc.WriteTo(OutS);
        Result := 'S=' + Bytes(TempBlob) + ';';
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        Doc.WriteTo(Keep, OutS);
        Result += 'SK=' + Bytes(TempBlob) + ';';
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        Doc.WriteTo(Again, OutS);
        Result += 'SI=' + Bytes(TempBlob) + ';';
        exit(Result);
    end;

    // The ASCII bytes, so that CR and LF are seen as written and the byte order mark is left out.
    local procedure Bytes(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InS: InStream;
        B: Byte;
        N: Integer;
        Result: Text;
    begin
        TempBlob.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.Read(B);
            N := B;
            if N <= 127 then
                Result += Char(N);
        end;
        exit(Show(Result));
    end;
}
