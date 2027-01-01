// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-readfrom-text-xmldocument-method
// Scope: in-scope. Which XML declarations XmlDocument.ReadFrom reads or refuses: standalone values, attribute order, repeated and
//   unknown attributes, version and encoding values, and declarations that WriteTo wrote from XmlDeclaration.Create.
// Forms: 1 Text, 2 InStream (UTF-8 bytes), 3 Text with XmlReadOptions, 4 InStream with XmlReadOptions; each with its return value
//   used and as a statement.
// Fixtures used: Temp Blob; self-contained codeunit 77318.
// Probe: written for al-runner issue 12872, observed on BC 28.5. Every literal asserted below is what BC produced.
// Results: a refused read gives 'The following exception was encountered when processing XML data: ''<what> Line L, position P.'' at
//   line L and position P.' with code Xml:Xml, and the target keeps its document. Only 'yes' and 'no' are accepted for
//   standalone. An empty or unknown encoding name is read from Text and refused from a stream.
// BC versions: 27, 28, 29

codeunit 77318 "XDL Declaration Tests"
{
    Subtype = Test;

    local procedure V(): Text
    begin
        exit('version="1.0" ');
    end;

    local procedure VE(): Text
    begin
        exit('version="1.0" encoding="utf-8" ');
    end;

    local procedure Lf(): Text
    var
        C: Char;
    begin
        C := 10;
        exit(Format(C));
    end;

    local procedure OneLine(Value: Text): Text
    var
        Cr: Char;
    begin
        Cr := 13;
        exit(Value.Replace(Format(Cr), '').Replace(Lf(), ''));
    end;

    local procedure Old(var Doc: XmlDocument)
    begin
        XmlDocument.ReadFrom('<old />', Doc);
        ClearLastError();
    end;

    local procedure Blob(Source: Text; var TempBlob: Codeunit "Temp Blob"; var InS: InStream)
    var
        Out: OutStream;
    begin
        TempBlob.CreateOutStream(Out, TextEncoding::UTF8);
        Out.WriteText(Source);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
    end;

    local procedure Read(Form: Integer; Source: Text; var Doc: XmlDocument): Boolean
    var
        TempBlob: Codeunit "Temp Blob";
        Options: XmlReadOptions;
        InS: InStream;
    begin
        Blob(Source, TempBlob, InS);
        case Form of
            1:
                exit(XmlDocument.ReadFrom(Source, Doc));
            2:
                exit(XmlDocument.ReadFrom(InS, Doc));
            3:
                exit(XmlDocument.ReadFrom(Source, Options, Doc));
            else
                exit(XmlDocument.ReadFrom(InS, Options, Doc));
        end;
    end;

    [TryFunction]
    local procedure Statement(Form: Integer; Source: Text; var Doc: XmlDocument)
    var
        TempBlob: Codeunit "Temp Blob";
        Options: XmlReadOptions;
        InS: InStream;
    begin
        Blob(Source, TempBlob, InS);
        case Form of
            1:
                XmlDocument.ReadFrom(Source, Doc);
            2:
                XmlDocument.ReadFrom(InS, Doc);
            3:
                XmlDocument.ReadFrom(Source, Options, Doc);
            else
                XmlDocument.ReadFrom(InS, Options, Doc);
        end;
    end;

    local procedure CheckText(Form: Integer; Doc: XmlDocument; Expected: Text)
    var
        Root: XmlElement;
    begin
        if (GetLastErrorText() <> Expected) or (GetLastErrorCode() <> 'Xml:Xml') then
            Error('Form %1: %2 [%3]', Form, GetLastErrorText(), GetLastErrorCode());
        Doc.GetRoot(Root);
        if Root.Name() <> 'old' then
            Error('Form %1 replaced the document', Form);
    end;

    local procedure Frame(What: Text; Line: Integer; Position: Integer): Text
    begin
        exit(StrSubstNo(
            'The following exception was encountered when processing XML data: ''%1 Line %2, position %3.'' at line %2 and position %3.',
            What, Line, Position));
    end;

    local procedure RefusedText(Source: Text; Expected: Text; First: Integer; Step: Integer)
    var
        Doc: XmlDocument;
        Form: Integer;
    begin
        Form := First;
        while Form <= 4 do begin
            Old(Doc);
            if Read(Form, Source, Doc) then
                Error('Form %1 read the document', Form);
            CheckText(Form, Doc, Expected);
            Old(Doc);
            if Statement(Form, Source, Doc) then
                Error('Form %1 as a statement did not raise', Form);
            CheckText(Form, Doc, Expected);
            Form += Step;
        end;
    end;

    local procedure Refused(Attributes: Text; What: Text; Line: Integer; Position: Integer)
    begin
        RefusedText('<?xml ' + Attributes + '?><r />', Frame(What, Line, Position), 1, 1);
    end;

    local procedure Syntax(Attributes: Text; Position: Integer)
    begin
        Refused(Attributes, 'Syntax for an XML declaration is invalid.', 1, Position);
    end;

    local procedure Reads(Attributes: Text; Declaration: Text; First: Integer; Step: Integer)
    var
        Doc: XmlDocument;
        Form: Integer;
    begin
        Form := First;
        while Form <= 4 do begin
            Old(Doc);
            if not Read(Form, '<?xml ' + Attributes + '?><r />', Doc) then
                Error('Form %1 refused: %2', Form, GetLastErrorText());
            CheckWritten(Form, Doc, Declaration);
            Old(Doc);
            if not Statement(Form, '<?xml ' + Attributes + '?><r />', Doc) then
                Error('Form %1 as a statement refused: %2', Form, GetLastErrorText());
            CheckWritten(Form, Doc, Declaration);
            Form += Step;
        end;
    end;

    local procedure CheckWritten(Form: Integer; Doc: XmlDocument; Declaration: Text)
    var
        Written: Text;
    begin
        Doc.WriteTo(Written);
        if OneLine(Written) <> '<?xml ' + Declaration + '?><r />' then
            Error('Form %1 wrote: %2', Form, Written);
    end;

    [Test]
    procedure Standalone_Yes()
    begin
        Reads(VE() + 'standalone="yes"', 'version="1.0" encoding="utf-8" standalone="yes"', 1, 1);
    end;

    [Test]
    procedure Standalone_No()
    begin
        Reads(VE() + 'standalone="no"', 'version="1.0" encoding="utf-8" standalone="no"', 1, 1);
    end;

    [Test]
    procedure Standalone_SingleQuotedYes()
    begin
        Reads(VE() + 'standalone=''yes''', 'version="1.0" encoding="utf-8" standalone="yes"', 1, 1);
    end;

    [Test]
    procedure Standalone_Absent()
    begin
        Reads(VE(), 'version="1.0" encoding="utf-8"', 1, 1);
    end;

    [Test]
    procedure VersionAlone()
    begin
        Reads('version="1.0"', 'version="1.0" encoding="utf-16"', 1, 1);
    end;

    [Test]
    procedure VersionAndStandalone()
    begin
        Reads(V() + 'standalone="yes"', 'version="1.0" encoding="utf-16" standalone="yes"', 1, 1);
    end;

    [Test]
    procedure Standalone_Empty()
    begin
        Syntax(VE() + 'standalone=""', 49);
    end;

    [Test]
    procedure Standalone_Maybe()
    begin
        Syntax(VE() + 'standalone="maybe"', 49);
    end;

    [Test]
    procedure Standalone_OtherCase()
    begin
        Syntax(VE() + 'standalone="Yes"', 49);
        Syntax(VE() + 'standalone="NO"', 49);
        Syntax(VE() + 'standalone="YES"', 49);
    end;

    [Test]
    procedure Standalone_Blanks()
    begin
        Syntax(VE() + 'standalone=" yes"', 49);
        Syntax(VE() + 'standalone="yes "', 49);
        Syntax(VE() + 'standalone="true"', 49);
    end;

    [Test]
    procedure Standalone_SingleQuotes()
    begin
        Syntax(VE() + 'standalone=''maybe''', 49);
        Syntax(VE() + 'standalone= ''''', 50);
    end;

    [Test]
    procedure Standalone_WithoutEncoding()
    begin
        Syntax(V() + 'standalone=""', 32);
    end;

    [Test]
    procedure Standalone_Place()
    begin
        Syntax(VE() + 'standalone = "maybe"', 51);
        Syntax(VE() + 'standalone="maybe"   ', 49);
        Syntax('   ' + VE() + '  standalone="maybe"', 54);
        Refused(VE() + Lf() + 'standalone="maybe"', 'Syntax for an XML declaration is invalid.', 2, 12);
        Refused(VE() + Lf() + Lf() + 'standalone = ''''', 'Syntax for an XML declaration is invalid.', 3, 14);
    end;

    [Test]
    procedure Reference_InStandalone()
    begin
        Syntax(VE() + 'standalone="ye&#115;"', 50);
        Syntax(VE() + 'standalone="&#121;es"', 50);
        Syntax(VE() + 'standalone="may&amp;be"', 50);
        Syntax(V() + 'standalone="mayb&#101;"', 33);
        Syntax(VE() + 'standalone="a&b"', 50);
        Syntax(VE() + 'standalone="<"', 50);
    end;

    [Test]
    procedure Reference_InVersion()
    begin
        Syntax('version="1.&#48;"', 16);
    end;

    [Test]
    procedure Order_Wrong()
    begin
        Syntax(V() + 'standalone="yes" encoding="utf-8" ', 38);
        Syntax('encoding="utf-8" ' + V(), 7);
        Syntax('standalone="yes" ' + V(), 7);
    end;

    [Test]
    procedure Version_Missing()
    begin
        Syntax('encoding="utf-8" ', 7);
        Syntax('standalone="yes"', 7);
        Syntax('', 7);
        Syntax('Version="1.0"', 7);
    end;

    [Test]
    procedure Attribute_Repeated()
    begin
        Syntax(V() + V(), 21);
        Syntax(VE() + 'encoding="utf-8" ', 38);
        Syntax(V() + 'standalone="yes" standalone="yes"', 38);
        Syntax(V() + 'encoding="utf-8" standalone="no" standalone="no"', 54);
    end;

    [Test]
    procedure Attribute_Unknown()
    begin
        Syntax(V() + 'foo="1"', 21);
        Syntax(V() + 'standalone="yes" foo="1"', 38);
        Syntax(VE() + 'Standalone="yes"', 38);
    end;

    [Test]
    procedure Attribute_NoBlank()
    begin
        Refused(V() + 'encoding="utf-8"standalone="yes"', '''standalone'' is an unexpected token. The expected token is ''?>''.', 1, 37);
        Refused('version="1.0"encoding="utf-8"', '''encoding'' is an unexpected token. The expected token is ''?>''.', 1, 20);
        Refused(V() + 'standalone="yes"x', '''x'' is an unexpected token. The expected token is ''?>''.', 1, 37);
    end;

    [Test]
    procedure Version_Other()
    begin
        Refused('version="" encoding="utf-8" ', 'Version number '''' is invalid.', 1, 16);
        Refused('version="1.1" encoding="utf-8" standalone=""', 'Version number ''1.1'' is invalid.', 1, 16);
        Refused('version="2.0" standalone="maybe" foo="1"', 'Version number ''2.0'' is invalid.', 1, 16);
    end;

    [Test]
    procedure Encoding_Empty_Text()
    begin
        Reads(V() + 'encoding=""', 'version="1.0" encoding=""', 1, 2);
    end;

    [Test]
    procedure Encoding_Empty_Stream()
    begin
        RefusedText('<?xml ' + V() + 'encoding=""?><r />', Frame('System does not support '''' encoding.', 1, 31), 2, 2);
    end;

    [Test]
    procedure Encoding_Unknown_Text()
    begin
        Reads(V() + 'encoding="bogus"', 'version="1.0" encoding="bogus"', 1, 2);
    end;

    [Test]
    procedure Encoding_Unknown_Stream()
    begin
        RefusedText('<?xml ' + V() + 'encoding="bogus"?><r />', Frame('System does not support ''bogus'' encoding.', 1, 31), 2, 2);
    end;

    [Test]
    procedure Encoding_Utf16_Text()
    begin
        RefusedText('<?xml ' + V() + 'encoding="utf-16" standalone="maybe"?><r />',
            Frame('Syntax for an XML declaration is invalid.', 1, 50), 1, 2);
    end;

    [Test]
    procedure Encoding_Utf16_Utf8Bytes()
    begin
        RefusedText('<?xml ' + V() + 'encoding="utf-16" standalone="maybe"?><r />',
            'The following exception was encountered when processing XML data: ''There is no Unicode byte order mark. Cannot switch to Unicode.'' at line 0 and position 0.',
            2, 2);
    end;

    // Builds a declaration, checks what WriteTo writes, and reads that back by Text and by InStream. An empty expected
    // text means the read succeeds.
    // 1 CR, 2 CRLF, 3 LF, 4 tab, 5 CR CR, 6 LF CR.
    local procedure Br(Kind: Integer): Text
    var
        Cr: Char;
        Tab: Char;
    begin
        Cr := 13;
        Tab := 9;
        case Kind of
            1:
                exit(Format(Cr));
            2:
                exit(Format(Cr) + Lf());
            3:
                exit(Lf());
            4:
                exit(Format(Tab));
            5:
                exit(Format(Cr) + Format(Cr));
            6:
                exit(Lf() + Format(Cr));
        end;
    end;

    local procedure NotToken(Attributes: Text; Line: Integer; Position: Integer)
    begin
        Refused(Attributes, '''standalone'' is an unexpected token. The expected token is ''?>''.', Line, Position);
    end;

    [Test]
    procedure Break_BeforeName()
    var
        Kind: Integer;
    begin
        for Kind := 1 to 3 do
            Refused('version="1.0"' + Br(Kind) + 'bogus="1"', 'Syntax for an XML declaration is invalid.', 2, 1);
        Syntax('version="1.0"' + Br(4) + 'bogus="1"', 21);
        for Kind := 5 to 6 do
            Refused('version="1.0"' + Br(Kind) + 'bogus="1"', 'Syntax for an XML declaration is invalid.', 3, 1);
    end;

    [Test]
    procedure Break_AroundEquals()
    var
        Kind: Integer;
    begin
        for Kind := 1 to 3 do
            Refused('version="1.0" standalone' + Br(Kind) + '=' + Br(Kind) + '"maybe"',
                'Syntax for an XML declaration is invalid.', 3, 1);
        Syntax('version="1.0" standalone' + Br(4) + '=' + Br(4) + '"maybe"', 34);
    end;

    [Test]
    procedure Break_NoAttributes()
    var
        Kind: Integer;
    begin
        for Kind := 1 to 3 do
            RefusedText('<?xml' + Br(Kind) + Br(Kind) + '?><r />',
                Frame('Syntax for an XML declaration is invalid.', 3, 1), 1, 1);
        RefusedText('<?xml' + Br(4) + Br(4) + '?><r />', Frame('Syntax for an XML declaration is invalid.', 1, 8), 1, 1);
    end;

    [Test]
    procedure Break_NoBlank()
    var
        Kind: Integer;
    begin
        for Kind := 1 to 3 do
            NotToken('version="1.0"' + Br(Kind) + 'encoding="utf-8"standalone="yes"', 2, 17);
        NotToken('version="1.0"' + Br(4) + 'encoding="utf-8"standalone="yes"', 1, 37);
    end;

    [Test]
    procedure Break_TwoLines()
    var
        Kind: Integer;
    begin
        for Kind := 1 to 3 do
            RefusedText('<?xml' + Br(Kind) + 'version="1.0"' + Br(Kind) + 'standalone="maybe"?><r />',
                Frame('Syntax for an XML declaration is invalid.', 3, 12), 1, 1);
        RefusedText('<?xml' + Br(4) + 'version="1.0"' + Br(4) + 'standalone="maybe"?><r />',
            Frame('Syntax for an XML declaration is invalid.', 1, 32), 1, 1);
    end;

    [Test]
    procedure Break_EmptyEncoding_Stream()
    var
        Kind: Integer;
    begin
        for Kind := 1 to 3 do
            RefusedText('<?xml version="1.0"' + Br(Kind) + 'encoding=""?><r />',
                Frame('System does not support '''' encoding.', 2, 11), 2, 2);
        RefusedText('<?xml version="1.0"' + Br(4) + 'encoding=""?><r />',
            Frame('System does not support '''' encoding.', 1, 31), 2, 2);
    end;

    [Test]
    procedure Break_InEncoding()
    var
        Kind: Integer;
    begin
        for Kind := 1 to 4 do
            Syntax('version="1.0" encoding="utf' + Br(Kind) + '8" standalone="maybe"', 31);
        Syntax('version="1.0" encoding="utf-8' + Br(1) + '"', 31);
        Syntax('version="1.0" encoding="utf-8' + Br(4) + '"', 31);
    end;

    [Test]
    procedure Break_InStandalone()
    begin
        Syntax('version="1.0" standalone="y' + Br(1) + 'es"', 33);
        Syntax('version="1.0" standalone="yes' + Br(3) + '"', 33);
    end;

    [Test]
    procedure Break_InVersion()
    begin
        Syntax('version="1.0' + Br(1) + '"', 16);
        Syntax('version="1.0' + Br(3) + '"', 16);
    end;

    [Test]
    procedure Break_Version()
    var
        Kind: Integer;
    begin
        for Kind := 1 to 3 do
            RefusedText('<?xml version=' + Br(Kind) + '"9.9"?><r />', Frame('Version number ''9.9'' is invalid.', 2, 2), 1, 1);
        RefusedText('<?xml version=' + Br(4) + '"9.9"?><r />', Frame('Version number ''9.9'' is invalid.', 1, 17), 1, 1);
    end;

    [Test]
    procedure Break_AfterDeclaration()
    var
        Doc: XmlDocument;
        Form: Integer;
    begin
        for Form := 1 to 4 do
            if not Read(Form, '<?xml version="1.0"' + Br(1) + '?>' + Br(1) + '<r />', Doc) then
                Error('Form %1 refused: %2', Form, GetLastErrorText());
    end;

    [Test]
    procedure NoBlank_ForeignEncoding_Text()
    begin
        RefusedText('<?xml version="1.0" encoding="utf-16"standalone="yes"?><r />',
            Frame('''standalone'' is an unexpected token. The expected token is ''?>''.', 1, 38), 1, 2);
        RefusedText('<?xml version="1.0" encoding="bogus"standalone="yes"?><r />',
            Frame('''standalone'' is an unexpected token. The expected token is ''?>''.', 1, 37), 1, 2);
    end;

    local procedure Utf16(Attributes: Text; ByteOrderMark: Boolean; var InS: InStream; var TempBlob: Codeunit "Temp Blob")
    var
        Out: OutStream;
        First: Byte;
        Second: Byte;
    begin
        Clear(TempBlob);
        TempBlob.CreateOutStream(Out, TextEncoding::UTF16);
        if ByteOrderMark then begin
            First := 255;
            Second := 254;
            Out.Write(First);
            Out.Write(Second);
        end;
        Out.WriteText('<?xml ' + Attributes + '?><r />');
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
    end;

    local procedure Utf16Refused(Attributes: Text; What: Text; Position: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        Doc: XmlDocument;
        InS: InStream;
        Marked: Boolean;
    begin
        for Marked := false to true do begin
            Old(Doc);
            Utf16(Attributes, Marked, InS, TempBlob);
            if XmlDocument.ReadFrom(InS, Doc) then
                Error('Byte order mark %1: read the document', Marked);
            CheckText(2, Doc, Frame(What, 1, Position));
        end;
    end;

    [Test]
    procedure Utf16_Stream_Reads()
    var
        TempBlob: Codeunit "Temp Blob";
        Doc: XmlDocument;
        InS: InStream;
        Marked: Boolean;
    begin
        for Marked := false to true do begin
            Utf16('version="1.0" standalone="yes"', Marked, InS, TempBlob);
            if not XmlDocument.ReadFrom(InS, Doc) then
                Error('Byte order mark %1: %2', Marked, GetLastErrorText());
        end;
    end;

    [Test]
    procedure Utf16_Stream_Faults()
    begin
        Utf16Refused('version="1.0" standalone="yes" encoding="utf-16"', 'Syntax for an XML declaration is invalid.', 38);
        Utf16Refused('standalone="yes"', 'Syntax for an XML declaration is invalid.', 7);
        Utf16Refused('version="1.0" version="1.0"', 'Syntax for an XML declaration is invalid.', 21);
        Utf16Refused('version="1.0" bogus="1"', 'Syntax for an XML declaration is invalid.', 21);
        Utf16Refused('', 'Syntax for an XML declaration is invalid.', 7);
        Utf16Refused('version="1.0" standalone="maybe"', 'Syntax for an XML declaration is invalid.', 32);
        Utf16Refused('version="1.0"standalone="yes"',
            '''standalone'' is an unexpected token. The expected token is ''?>''.', 20);
        Utf16Refused('version="9.9"', 'Version number ''9.9'' is invalid.', 16);
    end;

    [Test]
    procedure Utf16_Stream_EmptyEncoding()
    begin
        Utf16Refused('version="1.0" encoding=""', 'System does not support '''' encoding.', 31);
    end;

    local procedure WrittenAndReadBack(Encoding: Text; Standalone: Text; TextError: Text; StreamError: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Doc: XmlDocument;
        ReadBack: XmlDocument;
        Out: OutStream;
        InS: InStream;
        Written: Text;
    begin
        Doc := XmlDocument.Create();
        Doc.SetDeclaration(XmlDeclaration.Create('1.0', Encoding, Standalone));
        Doc.Add(XmlElement.Create('r'));
        Doc.WriteTo(Written);
        if OneLine(Written) <> StrSubstNo('<?xml version="1.0" encoding="%1" standalone="%2"?><r />', Encoding, Standalone) then
            Error('Written: %1', Written);
        Old(ReadBack);
        if XmlDocument.ReadFrom(Written, ReadBack) <> (TextError = '') then
            Error('Text: %1 %2', Written, GetLastErrorText());
        if TextError <> '' then
            CheckText(1, ReadBack, TextError);
        TempBlob.CreateOutStream(Out, TextEncoding::UTF8);
        Doc.WriteTo(Out);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        Old(ReadBack);
        if XmlDocument.ReadFrom(InS, ReadBack) <> (StreamError = '') then
            Error('InStream: %1', GetLastErrorText());
        if StreamError <> '' then
            CheckText(2, ReadBack, StreamError);
    end;

    local procedure BothRefused(Encoding: Text; Standalone: Text; Position: Integer)
    var
        Expected: Text;
    begin
        Expected := Frame('Syntax for an XML declaration is invalid.', 1, Position);
        WrittenAndReadBack(Encoding, Standalone, Expected, Expected);
    end;

    [Test]
    procedure WrittenBack_EmptyStandalone()
    begin
        BothRefused('UTF-8', '', 49);
        BothRefused('utf-8', '', 49);
    end;

    [Test]
    procedure WrittenBack_EmptyStandalone_Utf16()
    begin
        BothRefused('utf-16', '', 50);
    end;

    [Test]
    procedure WrittenBack_BothEmpty()
    begin
        WrittenAndReadBack('', '',
            Frame('Syntax for an XML declaration is invalid.', 1, 44),
            Frame('System does not support '''' encoding.', 1, 31));
    end;

    [Test]
    procedure WrittenBack_OtherStandalone()
    begin
        BothRefused('UTF-8', 'maybe', 49);
        BothRefused('UTF-8', 'Yes', 49);
        BothRefused('UTF-8', ' ', 49);
    end;

    [Test]
    procedure WrittenBack_YesNo()
    begin
        WrittenAndReadBack('UTF-8', 'yes', '', '');
        WrittenAndReadBack('utf-8', 'no', '', '');
    end;
}
