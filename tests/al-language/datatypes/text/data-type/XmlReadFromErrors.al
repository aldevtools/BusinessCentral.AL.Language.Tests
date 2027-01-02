// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-readfrom-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 76823
// Probe: written against a BC service tier (standalone extension first, then the corpus CI legs); every literal asserted below is what that tier produced.
//   BC 27.5, 28.5 and 29.0 gave the same result for every observation.
// Facts: the full error text, the Boolean return and the document left behind when XmlDocument.ReadFrom meets a character XML 1.0 does not allow
//   (see xml/XmlInvalidChars.al for which characters). Every observation is: ok or error, the result of the Boolean form, the last error text
//   and code, and the root of the target document afterwards (the target held <old/> before the call unless a test says otherwise).
//   - Forms: ReadFrom(Text, Doc), ReadFrom(Text, XmlReadOptions, Doc), ReadFrom(InStream, Doc), ReadFrom(InStream, XmlReadOptions, Doc), each as a statement
//     and as a Boolean expression.
//   - Positions of the character in the text (line and position in the error text), in an attribute value, in a comment, in CDATA and in a processing
//     instruction, and in an element or attribute name.
//   Results (identical on 27.5, 28.5 and 29.0):
//   - The error code is Xml:Xml. The text is: The following exception was encountered when processing XML data: ''<char>', hexadecimal value
//     0x<HEX>, is an invalid character. Line <L>, position <P>.' at line <L> and position <P>. The character is quoted raw (the tests show it as \uXXXX).
//     Line and position are those of the character, counted from 1 (a CR LF line end is one line).
//   - The same text for the statement form, the XmlReadOptions form and the InStream forms. The Boolean form does not raise: it returns false, and
//     GetLastErrorText and GetLastErrorCode hold the same text and code.
//   - A character in a comment, in CDATA and in a processing instruction raises the same way (the position is that of the character).
//     In an element or attribute name the text is different (names the character as not allowed in a name, or as an unexpected token).
//   - After the error the target document keeps what it held (an empty document stays empty).
// BC versions: 27, 28, 29

codeunit 76823 "LT Xml ReadFrom Errors"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Ch(Code: Integer): Text
    var
        C: Text[1];
    begin
        C[1] := Code;
        exit(C);
    end;

    local procedure NewLine(): Text
    begin
        exit(Ch(10));
    end;

    // The XML text for a position: 1 first character of the content, 2 inside a line, 3 third line, 4 CR LF line ends, 5 before the root, 6 after the root,
    // 7 attribute value, 8 attribute value on the second line, 9 comment, 10 CDATA, 11 processing instruction data, 12 element name, 13 attribute name.
    local procedure Xml(Position: Integer; Code: Integer): Text
    var
        C: Text;
        Lf: Text;
        CrLf: Text;
    begin
        C := Ch(Code);
        Lf := NewLine();
        CrLf := Ch(13) + Ch(10);
        case Position of
            1:
                exit('<a>' + C + '</a>');
            2:
                exit('<a>xy' + C + 'z</a>');
            3:
                exit('<a>' + Lf + '  <b>' + Lf + '    x' + C + 'y</b>' + Lf + '</a>');
            4:
                exit('<a>' + CrLf + '<b>x' + C + '</b>' + CrLf + '</a>');
            5:
                exit(C + '<a/>');
            6:
                exit('<a/>' + C);
            7:
                exit('<a b="x' + C + 'y"/>');
            8:
                exit('<a' + Lf + '  b="x' + C + '"/>');
            9:
                exit('<a><!--x' + C + 'y--></a>');
            10:
                exit('<a><![CDATA[x' + C + 'y]]></a>');
            11:
                exit('<a><?t x' + C + 'y?></a>');
            12:
                exit('<a' + C + '/>');
            13:
                exit('<a b' + C + '="1"/>');
        end;
    end;

    [TryFunction]
    local procedure TryText(Source: Text; var Doc: XmlDocument)
    begin
        XmlDocument.ReadFrom(Source, Doc);
    end;

    [TryFunction]
    local procedure TryTextBool(Source: Text; var Doc: XmlDocument; var Got: Boolean)
    begin
        Got := XmlDocument.ReadFrom(Source, Doc);
    end;

    [TryFunction]
    local procedure TryTextOpt(Source: Text; Preserve: Boolean; var Doc: XmlDocument)
    var
        Options: XmlReadOptions;
    begin
        Options.PreserveWhitespace(Preserve);
        XmlDocument.ReadFrom(Source, Options, Doc);
    end;

    [TryFunction]
    local procedure TryTextOptBool(Source: Text; Preserve: Boolean; var Doc: XmlDocument; var Got: Boolean)
    var
        Options: XmlReadOptions;
    begin
        Options.PreserveWhitespace(Preserve);
        Got := XmlDocument.ReadFrom(Source, Options, Doc);
    end;

    [TryFunction]
    local procedure TryStream(Source: Text; var Doc: XmlDocument)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Source);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        XmlDocument.ReadFrom(InS, Doc);
    end;

    [TryFunction]
    local procedure TryStreamBool(Source: Text; var Doc: XmlDocument; var Got: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Source);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        Got := XmlDocument.ReadFrom(InS, Doc);
    end;

    [TryFunction]
    local procedure TryStreamOpt(Source: Text; var Doc: XmlDocument)
    var
        TempBlob: Codeunit "Temp Blob";
        Options: XmlReadOptions;
        OutS: OutStream;
        InS: InStream;
    begin
        Options.PreserveWhitespace(true);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Source);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        XmlDocument.ReadFrom(InS, Options, Doc);
    end;

    [TryFunction]
    local procedure TryStreamOptBool(Source: Text; var Doc: XmlDocument; var Got: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        Options: XmlReadOptions;
        OutS: OutStream;
        InS: InStream;
    begin
        Options.PreserveWhitespace(true);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Source);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        Got := XmlDocument.ReadFrom(InS, Options, Doc);
    end;

    // Form: 1 Text statement, 2 Text Boolean, 3 Text options (whitespace kept) statement, 4 Text options Boolean, 5 options (whitespace dropped) statement,
    // 6 Stream statement, 7 Stream Boolean, 8 Stream options (whitespace kept) statement, 9 Stream options Boolean,
    // 10 Text options (whitespace dropped) Boolean, 11 Stream options (whitespace dropped) statement, 12 Stream options (whitespace dropped) Boolean.
    local procedure Read(Form: Integer; Source: Text; Prior: Text): Text
    var
        Doc: XmlDocument;
        Root: XmlElement;
        Got: Boolean;
        Ok: Boolean;
        Result: Text;
        RootName: Text;
    begin
        if Prior <> '' then
            XmlDocument.ReadFrom(Prior, Doc);
        ClearLastError();
        case Form of
            1:
                Ok := TryText(Source, Doc);
            2:
                Ok := TryTextBool(Source, Doc, Got);
            3:
                Ok := TryTextOpt(Source, true, Doc);
            4:
                Ok := TryTextOptBool(Source, true, Doc, Got);
            5:
                Ok := TryTextOpt(Source, false, Doc);
            6:
                Ok := TryStream(Source, Doc);
            7:
                Ok := TryStreamBool(Source, Doc, Got);
            8:
                Ok := TryStreamOpt(Source, Doc);
            9:
                Ok := TryStreamOptBool(Source, Doc, Got);
            10:
                Ok := TryTextOptBool(Source, false, Doc, Got);
            11:
                Ok := TryStreamDrop(Source, Doc);
            12:
                Ok := TryStreamDropBool(Source, Doc, Got);
        end;
        if Ok then
            Result := 'ok'
        else
            Result := 'error';
        if Form in [2, 4, 7, 9, 10, 12] then
            Result += ' got=' + Format(Got);
        Result += ' last=[' + GetLastErrorText() + '|' + GetLastErrorCode() + ']';
        ClearLastError();
        if Doc.GetRoot(Root) then
            RootName := Root.Name()
        else
            RootName := '-';
        exit(Result + ' root=' + RootName);
    end;

    local procedure Obs(Name: Text; Form: Integer; Position: Integer; Code: Integer)
    begin
        Observer.Observe(Name, Read(Form, Xml(Position, Code), '<old/>'));
    end;

    [Test]
    procedure Text_Statement_U0001_Positions()
    var
        Position: Integer;
    begin
        for Position := 1 to 6 do
            Obs('p' + Format(Position), 1, Position, 1);
        Observer.Expect('p1', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 4.'' at line 1 and position 4.|Xml:Xml] root=old');
        Observer.Expect('p2', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('p3', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 3, position 6.'' at line 3 and position 6.|Xml:Xml] root=old');
        Observer.Expect('p4', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 2, position 5.'' at line 2 and position 5.|Xml:Xml] root=old');
        Observer.Expect('p5', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] root=old');
        Observer.Expect('p6', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Statement_OtherCharacters()
    var
        Code: Integer;
        Codes: List of [Integer];
    begin
        Codes.AddRange(11, 31, 65534, 65535);
        foreach Code in Codes do begin
            Obs('p2 code ' + Format(Code), 1, 2, Code);
            Obs('p3 code ' + Format(Code), 1, 3, Code);
        end;
        Observer.Expect('p2 code 11', 'error last=[The following exception was encountered when processing XML data: ''''\u000B'', hexadecimal value 0x0B, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('p3 code 11', 'error last=[The following exception was encountered when processing XML data: ''''\u000B'', hexadecimal value 0x0B, is an invalid character. Line 3, position 6.'' at line 3 and position 6.|Xml:Xml] root=old');
        Observer.Expect('p2 code 31', 'error last=[The following exception was encountered when processing XML data: ''''\u001F'', hexadecimal value 0x1F, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('p3 code 31', 'error last=[The following exception was encountered when processing XML data: ''''\u001F'', hexadecimal value 0x1F, is an invalid character. Line 3, position 6.'' at line 3 and position 6.|Xml:Xml] root=old');
        Observer.Expect('p2 code 65534', 'error last=[The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('p3 code 65534', 'error last=[The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 3, position 6.'' at line 3 and position 6.|Xml:Xml] root=old');
        Observer.Expect('p2 code 65535', 'error last=[The following exception was encountered when processing XML data: ''''\uFFFF'', hexadecimal value 0xFFFF, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('p3 code 65535', 'error last=[The following exception was encountered when processing XML data: ''''\uFFFF'', hexadecimal value 0xFFFF, is an invalid character. Line 3, position 6.'' at line 3 and position 6.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Statement_AttributeValue()
    var
        Code: Integer;
        Codes: List of [Integer];
    begin
        Codes.AddRange(1, 31, 65534);
        foreach Code in Codes do begin
            Obs('attr code ' + Format(Code), 1, 7, Code);
            Obs('attr line 2 code ' + Format(Code), 1, 8, Code);
        end;
        Observer.Expect('attr code 1', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Expect('attr line 2 code 1', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 2, position 7.'' at line 2 and position 7.|Xml:Xml] root=old');
        Observer.Expect('attr code 31', 'error last=[The following exception was encountered when processing XML data: ''''\u001F'', hexadecimal value 0x1F, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Expect('attr line 2 code 31', 'error last=[The following exception was encountered when processing XML data: ''''\u001F'', hexadecimal value 0x1F, is an invalid character. Line 2, position 7.'' at line 2 and position 7.|Xml:Xml] root=old');
        Observer.Expect('attr code 65534', 'error last=[The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Expect('attr line 2 code 65534', 'error last=[The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 2, position 7.'' at line 2 and position 7.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Boolean_Form()
    begin
        Obs('p2', 2, 2, 1);
        Obs('p3', 2, 3, 1);
        Obs('attr', 2, 7, 1);
        Obs('p2 code 65534', 2, 2, 65534);
        Observer.Observe('unclosed', Read(2, '<a>', '<old/>'));
        Observer.Observe('valid', Read(2, '<a>x</a>', '<old/>'));
        Observer.Expect('p2', 'ok got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('p3', 'ok got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 3, position 6.'' at line 3 and position 6.|Xml:Xml] root=old');
        Observer.Expect('attr', 'ok got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Expect('p2 code 65534', 'ok got=No last=[The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('unclosed', 'ok got=No last=[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] root=old');
        Observer.Expect('valid', 'ok got=Yes last=[|] root=a');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Options_Form()
    begin
        Obs('keep stmt p3', 3, 3, 1);
        Obs('keep bool p3', 4, 3, 1);
        Obs('drop stmt p3', 5, 3, 1);
        Obs('keep stmt attr', 3, 7, 1);
        Obs('keep bool attr', 4, 7, 1);
        Observer.Observe('keep valid', Read(3, '<a>x</a>', '<old/>'));
        Observer.Expect('keep stmt p3', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 3, position 6.'' at line 3 and position 6.|Xml:Xml] root=old');
        Observer.Expect('keep bool p3', 'ok got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 3, position 6.'' at line 3 and position 6.|Xml:Xml] root=old');
        Observer.Expect('drop stmt p3', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 3, position 6.'' at line 3 and position 6.|Xml:Xml] root=old');
        Observer.Expect('keep stmt attr', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Expect('keep bool attr', 'ok got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Expect('keep valid', 'ok last=[|] root=a');
        Observer.Verify();
    end;

    [Test]
    procedure Stream_Form()
    begin
        Obs('stmt p2', 6, 2, 1);
        Obs('bool p2', 7, 2, 1);
        Obs('stmt p3', 6, 3, 1);
        Obs('stmt attr', 6, 7, 1);
        Obs('bool attr', 7, 7, 1);
        Obs('stmt code 65534', 6, 2, 65534);
        Observer.Observe('valid', Read(6, '<a>x</a>', '<old/>'));
        Observer.Expect('stmt p2', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('bool p2', 'ok got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('stmt p3', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 3, position 6.'' at line 3 and position 6.|Xml:Xml] root=old');
        Observer.Expect('stmt attr', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Expect('bool attr', 'ok got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Expect('stmt code 65534', 'error last=[The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('valid', 'ok last=[|] root=a');
        Observer.Verify();
    end;

    [Test]
    procedure Stream_Options_Form()
    begin
        Obs('stmt p3', 8, 3, 1);
        Obs('bool p3', 9, 3, 1);
        Obs('stmt attr', 8, 7, 1);
        Observer.Observe('valid', Read(8, '<a>x</a>', '<old/>'));
        Observer.Expect('stmt p3', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 3, position 6.'' at line 3 and position 6.|Xml:Xml] root=old');
        Observer.Expect('bool p3', 'ok got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 3, position 6.'' at line 3 and position 6.|Xml:Xml] root=old');
        Observer.Expect('stmt attr', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Expect('valid', 'ok last=[|] root=a');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Comment_CData_ProcessingInstruction_U0001()
    var
        Position: Integer;
    begin
        for Position := 9 to 11 do
            Obs('text pos ' + Format(Position), 1, Position, 1);
        Observer.Expect('text pos 9', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Expect('text pos 10', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 14.'' at line 1 and position 14.|Xml:Xml] root=old');
        Observer.Expect('text pos 11', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Comment_CData_ProcessingInstruction_U000B()
    var
        Position: Integer;
    begin
        for Position := 9 to 11 do
            Obs('text pos ' + Format(Position), 1, Position, 11);
        Observer.Expect('text pos 9', 'error last=[The following exception was encountered when processing XML data: ''''\u000B'', hexadecimal value 0x0B, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Expect('text pos 10', 'error last=[The following exception was encountered when processing XML data: ''''\u000B'', hexadecimal value 0x0B, is an invalid character. Line 1, position 14.'' at line 1 and position 14.|Xml:Xml] root=old');
        Observer.Expect('text pos 11', 'error last=[The following exception was encountered when processing XML data: ''''\u000B'', hexadecimal value 0x0B, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Comment_CData_ProcessingInstruction_UFFFE()
    var
        Position: Integer;
    begin
        for Position := 9 to 11 do
            Obs('text pos ' + Format(Position), 1, Position, 65534);
        Observer.Expect('text pos 9', 'error last=[The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Expect('text pos 10', 'error last=[The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 14.'' at line 1 and position 14.|Xml:Xml] root=old');
        Observer.Expect('text pos 11', 'error last=[The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure Stream_Comment_CData_ProcessingInstruction_U0001()
    var
        Position: Integer;
    begin
        for Position := 9 to 11 do
            Obs('stream pos ' + Format(Position), 6, Position, 1);
        Observer.Expect('stream pos 9', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Expect('stream pos 10', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 14.'' at line 1 and position 14.|Xml:Xml] root=old');
        Observer.Expect('stream pos 11', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure Stream_Comment_CData_ProcessingInstruction_U000B()
    var
        Position: Integer;
    begin
        for Position := 9 to 11 do
            Obs('stream pos ' + Format(Position), 6, Position, 11);
        Observer.Expect('stream pos 9', 'error last=[The following exception was encountered when processing XML data: ''''\u000B'', hexadecimal value 0x0B, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Expect('stream pos 10', 'error last=[The following exception was encountered when processing XML data: ''''\u000B'', hexadecimal value 0x0B, is an invalid character. Line 1, position 14.'' at line 1 and position 14.|Xml:Xml] root=old');
        Observer.Expect('stream pos 11', 'error last=[The following exception was encountered when processing XML data: ''''\u000B'', hexadecimal value 0x0B, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure Stream_Comment_CData_ProcessingInstruction_UFFFE()
    var
        Position: Integer;
    begin
        for Position := 9 to 11 do
            Obs('stream pos ' + Format(Position), 6, Position, 65534);
        Observer.Expect('stream pos 9', 'error last=[The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Expect('stream pos 10', 'error last=[The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 14.'' at line 1 and position 14.|Xml:Xml] root=old');
        Observer.Expect('stream pos 11', 'error last=[The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Names()
    begin
        Obs('element name', 1, 12, 1);
        Obs('attribute name', 1, 13, 1);
        Obs('element name 65534', 1, 12, 65534);
        Obs('before root', 2, 5, 1);
        Obs('after root', 2, 6, 1);
        Obs('crlf', 1, 4, 1);
        Observer.Expect('element name', 'error last=[The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Expect('attribute name', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'' is an unexpected token. The expected token is ''=''. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Expect('element name 65534', 'error last=[The following exception was encountered when processing XML data: ''The ''\uFFFE'' character, hexadecimal value 0xFFFE, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Expect('before root', 'ok got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] root=old');
        Observer.Expect('after root', 'ok got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Expect('crlf', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 2, position 5.'' at line 2 and position 5.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure State_Prior_Document()
    begin
        Observer.Observe('stmt empty', Read(1, Xml(2, 1), ''));
        Observer.Observe('bool empty', Read(2, Xml(2, 1), ''));
        Observer.Observe('stmt old', Read(1, Xml(2, 1), '<old/>'));
        Observer.Observe('bool old', Read(2, Xml(2, 1), '<old/>'));
        Observer.Observe('opt old', Read(3, Xml(2, 1), '<old/>'));
        Observer.Observe('stream empty', Read(6, Xml(2, 1), ''));
        Observer.Observe('stream old', Read(6, Xml(2, 1), '<old/>'));
        Observer.Observe('stream bool old', Read(7, Xml(2, 1), '<old/>'));
        Observer.Expect('stmt empty', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=-');
        Observer.Expect('bool empty', 'ok got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=-');
        Observer.Expect('stmt old', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('bool old', 'ok got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('opt old', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('stream empty', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=-');
        Observer.Expect('stream old', 'error last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('stream bool old', 'ok got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    // ---- Every place of a forbidden character, every form of ReadFrom (al-runner issues 10171 and 10038) ----
    // Each [Test] from here on reads its documents with XmlDocument.ReadFrom in the twelve forms of Read: Text and InStream, without XmlReadOptions and with
    // PreserveWhitespace true and false, each as a statement and as a Boolean expression. The characters are both ends of every range that XML 1.0 does not
    // allow, and U+0002; the EveryCharacter tests and the first tests of the element and attribute name take all 30.
    // Measured on a local BC 28.5 service tier; the corpus CI legs check the same literals on 27.5, 28.5 and 29.0.
    // Places: element, attribute and processing instruction names, prefixes, end tags, entities, the start of a comment and of CDATA, the XML declaration, the
    // document type; text, attribute values, comments, CDATA and processing instruction data at several places and after LF, CR LF and a lone CR; before and
    // after the root. Then halves of a surrogate pair, and streams that are not plain UTF-8 read from the start.
    // The twelve forms agree for every document but two kinds: U+FFFE and U+FFFF inside the XML declaration (InStream forms give another error), and half of a
    // surrogate pair (an InStream holds U+FFFD instead).
    // Not covered: U+0000 (Ch(0) is an empty text), several reads through one XmlReadOptions, an XmlPort import.

    // For the tests from here on: no value of an earlier test that stopped with an error is left in the observer.
    local procedure Initialize()
    var
        ALTFixtureCleanup: Codeunit ALTFixtureCleanup;
    begin
        ALTFixtureCleanup.Initialize();
        Clear(Observer);
        ClearLastError();
    end;

    // The documents of the EveryForm tests: ~ stands for the character, \r and \n for CR and LF, \u for U+00E4, \p for the character pair of U+1F600.
    local procedure Document(Pattern: Text; Code: Integer): Text
    begin
        exit(Pattern.Replace('\r', Ch(13)).Replace('\n', Ch(10)).Replace('\u', Ch(228)).Replace('\p', Ch(55357) + Ch(56832)).Replace('~', Ch(Code)));
    end;

    local procedure HexOf(Code: Integer): Text
    var
        Digits: Text;
        Hex: Text;
    begin
        Digits := '0123456789ABCDEF';
        repeat
            Hex := CopyStr(Digits, Code mod 16 + 1, 1) + Hex;
            Code := Code div 16;
        until Code = 0;
        exit('0x' + PadStr('', StrLen(Hex) mod 2, '0') + Hex);
    end;

    // U+0001, U+0002 and both ends of every range of characters that XML 1.0 does not allow.
    local procedure RangeEnds() Codes: List of [Integer]
    begin
        Codes.AddRange(1, 2, 8, 11, 12, 14, 31, 65534, 65535);
    end;

    local procedure EveryForbidden() Codes: List of [Integer]
    var
        Code: Integer;
    begin
        for Code := 1 to 31 do
            if not (Code in [9, 10, 13]) then
                Codes.Add(Code);
        Codes.AddRange(65534, 65535);
    end;

    // The first and the last half of a surrogate pair, each alone.
    local procedure HalfPairs() Codes: List of [Integer]
    begin
        Codes.AddRange(55296, 57343);
    end;

    local procedure Append(var Lists: Dictionary of [Text, Text]; ListKey: Text; Item: Integer)
    begin
        if Lists.ContainsKey(ListKey) then
            Lists.Set(ListKey, Lists.Get(ListKey) + ',' + Format(Item, 0, 9))
        else
            Lists.Add(ListKey, Format(Item, 0, 9));
    end;

    // What the twelve forms of Read give for one document with each of the characters, equal results together. A statement that raises and a Boolean form
    // that returns false are both 'fails'. In the error text <c> stands for the character itself and <hex> for its number. 'all' means that every form gives
    // this result for every character; else each result names its characters and, for these, all of its forms.
    local procedure EveryForm(Name: Text; Pattern: Text; Codes: List of [Integer])
    var
        CodesOf: Dictionary of [Text, Text];
        FormsOf: Dictionary of [Text, Text];
        Code: Integer;
        Form: Integer;
        Got: Text;
        Result: Text;
    begin
        foreach Code in Codes do begin
            Clear(FormsOf);
            for Form := 1 to 12 do begin
                Got := Read(Form, Document(Pattern, Code), '<old/>');
                Got := Got.Replace(HexOf(Code), '<hex>').Replace(Ch(Code), '<c>');
                if Form in [2, 4, 7, 9, 10, 12] then
                    Got := Got.Replace('ok got=No last=', 'fails last=')
                else
                    Got := Got.Replace('error last=', 'fails last=');
                Append(FormsOf, Got, Form);
            end;
            foreach Got in FormsOf.Keys() do
                Append(CodesOf, 'forms ' + FormsOf.Get(Got) + ': ' + Got, Code);
        end;
        foreach Got in CodesOf.Keys() do begin
            if Result <> '' then
                Result += '; ';
            if CodesOf.Count() = 1 then
                Result += 'all ' + Format(Codes.Count() * 12) + ', ' + Got
            else
                Result += 'characters ' + CodesOf.Get(Got) + ', ' + Got;
        end;
        Observer.Observe(Name, Result.Replace('forms 1,2,3,4,5,6,7,8,9,10,11,12: ', 'every form: '));
    end;

    [TryFunction]
    local procedure TryStreamDrop(Source: Text; var Doc: XmlDocument)
    var
        TempBlob: Codeunit "Temp Blob";
        Options: XmlReadOptions;
        OutS: OutStream;
        InS: InStream;
    begin
        Options.PreserveWhitespace(false);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Source);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        XmlDocument.ReadFrom(InS, Options, Doc);
    end;

    [TryFunction]
    local procedure TryStreamDropBool(Source: Text; var Doc: XmlDocument; var Got: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        Options: XmlReadOptions;
        OutS: OutStream;
        InS: InStream;
    begin
        Options.PreserveWhitespace(false);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Source);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        Got := XmlDocument.ReadFrom(InS, Options, Doc);
    end;

    // The document in a stream that is not plain UTF-8 read from its start. Way: 1 UTF-16, 2 UTF-8 with a byte order mark, 3 written as UTF-8 and
    // read through an InStream of TextEncoding Windows, 4 UTF-8 read on after the first line was taken from the stream.
    [TryFunction]
    local procedure TryOtherStream(Way: Integer; Source: Text; var Doc: XmlDocument; var Got: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
    begin
        case Way of
            1:
                begin
                    TempBlob.CreateOutStream(OutS, TextEncoding::UTF16);
                    OutS.WriteText(Source);
                    TempBlob.CreateInStream(InS, TextEncoding::UTF16);
                end;
            2:
                begin
                    TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
                    OutS.WriteText(Ch(65279) + Source);
                    TempBlob.CreateInStream(InS, TextEncoding::UTF8);
                end;
            3:
                begin
                    TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
                    OutS.WriteText(Source);
                    TempBlob.CreateInStream(InS, TextEncoding::Windows);
                end;
            4:
                begin
                    TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
                    OutS.WriteText('first' + Ch(13) + Ch(10) + Source);
                    TempBlob.CreateInStream(InS, TextEncoding::UTF8);
                    InS.ReadText(Line);
                end;
        end;
        Got := XmlDocument.ReadFrom(InS, Doc);
    end;

    local procedure OtherStream(Way: Integer; Pattern: Text; Code: Integer): Text
    var
        Doc: XmlDocument;
        Root: XmlElement;
        Got: Boolean;
        Ok: Boolean;
        Result: Text;
    begin
        ClearLastError();
        Ok := TryOtherStream(Way, Document(Pattern, Code), Doc, Got);
        Result := Format(Ok) + ' got=' + Format(Got) + ' last=[' + GetLastErrorText() + '|' + GetLastErrorCode() + ']';
        ClearLastError();
        if Doc.GetRoot(Root) then
            Result += ' root=' + Root.Name();
        exit(Result);
    end;

    local procedure OtherStreams(Way: Integer)
    begin
        Observer.Observe('element name', OtherStream(Way, '<a~/>', 1));
        Observer.Observe('attribute name', OtherStream(Way, '<a b~="1"/>', 1));
        Observer.Observe('text', OtherStream(Way, '<a>x~y</a>', 1));
        Observer.Observe('text 65534', OtherStream(Way, '<a>x~y</a>', 65534));
        Observer.Observe('attribute value', OtherStream(Way, '<a b="x~"/>', 1));
        Observer.Observe('before the root', OtherStream(Way, '~<a/>', 1));
    end;

    [Test]
    procedure ReadFrom_ElementName_Suffixes_EveryForm()
    begin
        Initialize();
        EveryForm('empty', '<a~/>', EveryForbidden());
        EveryForm('letter after', '<a~b/>', EveryForbidden());
        EveryForm('open tag', '<a~>x</a>', EveryForbidden());
        EveryForm('letter and open tag', '<a~b>x</a>', EveryForbidden());
        Observer.Expect('empty', 'all 360, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Expect('letter after', 'all 360, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Expect('open tag', 'all 360, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Expect('letter and open tag', 'all 360, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_ElementName_BeforeAttribute_EveryForm()
    begin
        Initialize();
        EveryForm('attribute', '<a~ b="1"/>', RangeEnds());
        EveryForm('blank', '<a~ />', RangeEnds());
        EveryForm('line feed', '<a~\n/>', RangeEnds());
        Observer.Expect('attribute', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Expect('blank', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Expect('line feed', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_ElementName_EndOfText_EveryForm()
    begin
        Initialize();
        EveryForm('at the end', '<a~', RangeEnds());
        EveryForm('letter, then end', '<a~b', RangeEnds());
        EveryForm('bracket, then end', '<a~>', RangeEnds());
        Observer.Expect('at the end', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] root=old');
        Observer.Expect('letter, then end', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Expect('bracket, then end', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_ElementName_Child_EveryForm()
    begin
        Initialize();
        EveryForm('first child', '<r><a~/></r>', RangeEnds());
        EveryForm('after a sibling', '<r>x<b/><a~/></r>', RangeEnds());
        EveryForm('after a comment', '<r><!--x--><a~/></r>', RangeEnds());
        Observer.Expect('first child', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('after a sibling', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 11.'' at line 1 and position 11.|Xml:Xml] root=old');
        Observer.Expect('after a comment', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 14.'' at line 1 and position 14.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_ElementName_OtherLines_EveryForm()
    begin
        Initialize();
        EveryForm('line feed', '<r>\n <a~/></r>', RangeEnds());
        EveryForm('CR LF', '<r>\r\n <a~/></r>', RangeEnds());
        EveryForm('lone CR', '<r>\r <a~/></r>', RangeEnds());
        EveryForm('before the root', '\n<a~/>', RangeEnds());
        Observer.Expect('line feed', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 2, position 4.'' at line 2 and position 4.|Xml:Xml] root=old');
        Observer.Expect('CR LF', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 2, position 4.'' at line 2 and position 4.|Xml:Xml] root=old');
        Observer.Expect('lone CR', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 2, position 4.'' at line 2 and position 4.|Xml:Xml] root=old');
        Observer.Expect('before the root', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 2, position 3.'' at line 2 and position 3.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_ElementName_OtherNames_EveryForm()
    begin
        Initialize();
        EveryForm('long', '<abc~/>', RangeEnds());
        EveryForm('digit', '<a1~/>', RangeEnds());
        EveryForm('dot', '<a.~/>', RangeEnds());
        EveryForm('hyphen', '<a-~/>', RangeEnds());
        EveryForm('underscore', '<_~/>', RangeEnds());
        EveryForm('not ASCII', '<\u~/>', RangeEnds());
        EveryForm('xml', '<xmla~/>', RangeEnds());
        Observer.Expect('long', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Expect('digit', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 4.'' at line 1 and position 4.|Xml:Xml] root=old');
        Observer.Expect('dot', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 4.'' at line 1 and position 4.|Xml:Xml] root=old');
        Observer.Expect('hyphen', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 4.'' at line 1 and position 4.|Xml:Xml] root=old');
        Observer.Expect('underscore', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Expect('not ASCII', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Expect('xml', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_ElementName_Prefix_EveryForm()
    begin
        Initialize();
        EveryForm('local name', '<p:a~ xmlns:p="u"/>', RangeEnds());
        EveryForm('prefix not declared', '<p:a~/>', RangeEnds());
        EveryForm('in the prefix', '<p~:a xmlns:p="u"/>', RangeEnds());
        EveryForm('after the colon', '<p:~a xmlns:p="u"/>', RangeEnds());
        Observer.Expect('local name', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Expect('prefix not declared', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Expect('in the prefix', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Expect('after the colon', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''Name cannot begin with the ''<c>'' character, hexadecimal value <hex>. Line 1, position 4.'' at line 1 and position 4.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_ElementName_FirstCharacter_EveryForm()
    begin
        Initialize();
        EveryForm('before the name', '<~a/>', RangeEnds());
        EveryForm('instead of the name', '<~/>', RangeEnds());
        EveryForm('child', '<r><~a/></r>', RangeEnds());
        Observer.Expect('before the name', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''Name cannot begin with the ''<c>'' character, hexadecimal value <hex>. Line 1, position 2.'' at line 1 and position 2.|Xml:Xml] root=old');
        Observer.Expect('instead of the name', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''Name cannot begin with the ''<c>'' character, hexadecimal value <hex>. Line 1, position 2.'' at line 1 and position 2.|Xml:Xml] root=old');
        Observer.Expect('child', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''Name cannot begin with the ''<c>'' character, hexadecimal value <hex>. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_ElementTag_AfterBlank_EveryForm()
    begin
        Initialize();
        EveryForm('before the slash', '<a ~/>', RangeEnds());
        EveryForm('before an attribute', '<a ~b="1"/>', RangeEnds());
        EveryForm('after the slash', '<a/~>', RangeEnds());
        Observer.Expect('before the slash', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''Name cannot begin with the ''<c>'' character, hexadecimal value <hex>. Line 1, position 4.'' at line 1 and position 4.|Xml:Xml] root=old');
        Observer.Expect('before an attribute', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''Name cannot begin with the ''<c>'' character, hexadecimal value <hex>. Line 1, position 4.'' at line 1 and position 4.|Xml:Xml] root=old');
        Observer.Expect('after the slash', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''/'' is an unexpected token. The expected token is ''>''. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_EndTag_EveryForm()
    begin
        Initialize();
        EveryForm('after the name', '<a></a~>', RangeEnds());
        EveryForm('before the name', '<a></~a>', RangeEnds());
        EveryForm('after a blank', '<a></a ~>', RangeEnds());
        EveryForm('inside the name', '<ab></a~b>', RangeEnds());
        Observer.Expect('after the name', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''>''. Line 1, position 7.'' at line 1 and position 7.|Xml:Xml] root=old');
        Observer.Expect('before the name', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''Name cannot begin with the ''<c>'' character, hexadecimal value <hex>. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('after a blank', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''>''. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Expect('inside the name', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''ab'' start tag on line 1 position 2 does not match the end tag of ''a''. Line 1, position 7.'' at line 1 and position 7.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_AttributeName_EveryForm()
    begin
        Initialize();
        EveryForm('before the equal sign', '<a b~="1"/>', EveryForbidden());
        EveryForm('letter after', '<a b~c="1"/>', EveryForbidden());
        Observer.Expect('before the equal sign', 'all 360, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Expect('letter after', 'all 360, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_AttributeName_BlankOrEnd_EveryForm()
    begin
        Initialize();
        EveryForm('blank after', '<a b~ ="1"/>', RangeEnds());
        EveryForm('slash after', '<a b~/>', RangeEnds());
        EveryForm('end of text', '<a b~', RangeEnds());
        EveryForm('after a blank', '<a b ~="1"/>', RangeEnds());
        Observer.Expect('blank after', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Expect('slash after', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Expect('end of text', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Expect('after a blank', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_AttributeName_SecondAttribute_EveryForm()
    begin
        Initialize();
        EveryForm('second', '<a b="1" c~="2"/>', RangeEnds());
        EveryForm('repeated', '<a b="1" b~="2"/>', RangeEnds());
        EveryForm('third', '<a b="1" c="2" d~="3"/>', RangeEnds());
        EveryForm('repeated before', '<a b="1" b="2" c~="3"/>', RangeEnds());
        Observer.Expect('second', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 11.'' at line 1 and position 11.|Xml:Xml] root=old');
        Observer.Expect('repeated', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 11.'' at line 1 and position 11.|Xml:Xml] root=old');
        Observer.Expect('third', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 17.'' at line 1 and position 17.|Xml:Xml] root=old');
        Observer.Expect('repeated before', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 17.'' at line 1 and position 17.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_AttributeName_ChildAndLines_EveryForm()
    begin
        Initialize();
        EveryForm('child', '<r><a b~="1"/></r>', RangeEnds());
        EveryForm('line feed', '<a\n b~="1"/>', RangeEnds());
        EveryForm('CR LF', '<a\r\n b~="1"/>', RangeEnds());
        EveryForm('open tag', '<a b~="1">x</a>', RangeEnds());
        EveryForm('single quotes', '<a b~=''1''/>', RangeEnds());
        Observer.Expect('child', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Expect('line feed', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 2, position 3.'' at line 2 and position 3.|Xml:Xml] root=old');
        Observer.Expect('CR LF', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 2, position 3.'' at line 2 and position 3.|Xml:Xml] root=old');
        Observer.Expect('open tag', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Expect('single quotes', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_AttributeName_PrefixAndNamespace_EveryForm()
    begin
        Initialize();
        EveryForm('local name', '<a p:b~="1" xmlns:p="u"/>', RangeEnds());
        EveryForm('in the prefix', '<a p~:b="1" xmlns:p="u"/>', RangeEnds());
        EveryForm('after the colon', '<a p:~b="1" xmlns:p="u"/>', RangeEnds());
        EveryForm('xmlns', '<a xmlns~="u"/>', RangeEnds());
        EveryForm('xmlns prefix', '<a xmlns:p~="u"/>', RangeEnds());
        EveryForm('xml:lang', '<a xml:lang~="x"/>', RangeEnds());
        Observer.Expect('local name', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 7.'' at line 1 and position 7.|Xml:Xml] root=old');
        Observer.Expect('in the prefix', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Expect('after the colon', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''Name cannot begin with the ''<c>'' character, hexadecimal value <hex>. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('xmlns', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Expect('xmlns prefix', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 11.'' at line 1 and position 11.|Xml:Xml] root=old');
        Observer.Expect('xml:lang', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 12.'' at line 1 and position 12.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Attribute_AroundTheValue_EveryForm()
    begin
        Initialize();
        EveryForm('before the quote', '<a b=~"1"/>', RangeEnds());
        EveryForm('after the quote', '<a b="1"~/>', RangeEnds());
        EveryForm('instead of a blank', '<a b="1"~c="2"/>', RangeEnds());
        Observer.Expect('before the quote', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''"'' or ''''''. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('after the quote', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''Name cannot begin with the ''<c>'' character, hexadecimal value <hex>. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Expect('instead of a blank', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''Name cannot begin with the ''<c>'' character, hexadecimal value <hex>. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_ProcessingInstruction_Target_EveryForm()
    begin
        Initialize();
        EveryForm('after the target', '<a><?t~?></a>', RangeEnds());
        EveryForm('before the data', '<a><?t~ x?></a>', RangeEnds());
        EveryForm('first', '<a><?~t?></a>', RangeEnds());
        EveryForm('before the root', '<?t~?><a/>', RangeEnds());
        Observer.Expect('after the target', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 7.'' at line 1 and position 7.|Xml:Xml] root=old');
        Observer.Expect('before the data', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 7.'' at line 1 and position 7.|Xml:Xml] root=old');
        Observer.Expect('first', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''Name cannot begin with the ''<c>'' character, hexadecimal value <hex>. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('before the root', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 4.'' at line 1 and position 4.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Entity_EveryForm()
    begin
        Initialize();
        EveryForm('in the name', '<a>&l~t;</a>', RangeEnds());
        EveryForm('first', '<a>&~lt;</a>', RangeEnds());
        EveryForm('decimal', '<a>&#~1;</a>', RangeEnds());
        EveryForm('hexadecimal', '<a>&#x~1;</a>', RangeEnds());
        EveryForm('before the semicolon', '<a>&lt~;</a>', RangeEnds());
        Observer.Expect('in the name', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is '';''. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('first', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''An error occurred while parsing EntityName. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Expect('decimal', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''Invalid syntax for a decimal numeric entity reference. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('hexadecimal', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''Invalid syntax for a hexadecimal numeric entity reference. Line 1, position 7.'' at line 1 and position 7.|Xml:Xml] root=old');
        Observer.Expect('before the semicolon', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is '';''. Line 1, position 7.'' at line 1 and position 7.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_MarkupStart_EveryForm()
    begin
        Initialize();
        EveryForm('comment', '<a><!-~- x--></a>', RangeEnds());
        EveryForm('CDATA', '<a><![CDATA~[x]]></a>', RangeEnds());
        EveryForm('exclamation mark', '<a><!~-- x--></a>', RangeEnds());
        Observer.Expect('comment', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''-''. Line 1, position 7.'' at line 1 and position 7.|Xml:Xml] root=old');
        Observer.Expect('CDATA', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''CDATA'' is an unexpected token. The expected token is ''CDATA[''. Line 1, position 7.'' at line 1 and position 7.|Xml:Xml] root=old');
        Observer.Expect('exclamation mark', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''<!--'' or ''<[CDATA[''. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Declaration_Target_EveryForm()
    begin
        Initialize();
        EveryForm('after xml', '<?xml~ version="1.0"?><a/>', RangeEnds());
        Observer.Expect('after xml', 'characters 1,2,8,11,12,14,31, every form: fails last=[The following exception was encountered when processing XML data: ''Name cannot begin with the ''<c>'' character, hexadecimal value <hex>. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old; characters 65534,65535, forms 1,2,3,4,5,10: fails last=[The following exception was encountered when processing XML data: ''Name cannot begin with the ''<c>'' character, hexadecimal value <hex>. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old; characters 65534,65535, forms 6,7,8,9,11,12: fails last=[The following exception was encountered when processing XML data: ''Unexpected XML declaration. The XML declaration must be the first node in the document, and no whitespace characters are allowed to appear before it. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Declaration_VersionName_EveryForm()
    begin
        Initialize();
        EveryForm('version name', '<?xml version~="1.0"?><a/>', RangeEnds());
        Observer.Expect('version name', 'characters 1,2,8,11,12,14,31, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 14.'' at line 1 and position 14.|Xml:Xml] root=old; characters 65534,65535, forms 1,2,3,4,5,10: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 14.'' at line 1 and position 14.|Xml:Xml] root=old; characters 65534,65535, forms 6,7,8,9,11,12: fails last=[The following exception was encountered when processing XML data: ''Syntax for an XML declaration is invalid. Line 1, position 7.'' at line 1 and position 7.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Declaration_VersionValue_EveryForm()
    begin
        Initialize();
        EveryForm('version value', '<?xml version="1.0~"?><a/>', RangeEnds());
        Observer.Expect('version value', 'characters 1,2,8,11,12,14,31, every form: fails last=[The following exception was encountered when processing XML data: ''Syntax for an XML declaration is invalid. Line 1, position 16.'' at line 1 and position 16.|Xml:Xml] root=old; characters 65534,65535, forms 1,2,3,4,5,10: fails last=[The following exception was encountered when processing XML data: ''Syntax for an XML declaration is invalid. Line 1, position 16.'' at line 1 and position 16.|Xml:Xml] root=old; characters 65534,65535, forms 6,7,8,9,11,12: fails last=[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 25.'' at line 1 and position 25.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Declaration_End_EveryForm()
    begin
        Initialize();
        EveryForm('before the end', '<?xml version="1.0"~?><a/>', RangeEnds());
        Observer.Expect('before the end', 'characters 1,2,8,11,12,14,31, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''?>''. Line 1, position 20.'' at line 1 and position 20.|Xml:Xml] root=old; characters 65534,65535, forms 1,2,3,4,5,10: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''?>''. Line 1, position 20.'' at line 1 and position 20.|Xml:Xml] root=old; characters 65534,65535, forms 6,7,8,9,11,12: fails last=[The following exception was encountered when processing XML data: ''''ï'' is an unexpected token. The expected token is ''?>''. Line 1, position 20.'' at line 1 and position 20.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Declaration_Before_EveryForm()
    begin
        Initialize();
        EveryForm('before the declaration', '~<?xml version="1.0"?><a/>', RangeEnds());
        Observer.Expect('before the declaration', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Declaration_After_EveryForm()
    begin
        Initialize();
        EveryForm('after the declaration', '<?xml version="1.0"?>~<a/>', RangeEnds());
        Observer.Expect('after the declaration', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 22.'' at line 1 and position 22.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_AfterDeclaration_EveryForm()
    begin
        Initialize();
        EveryForm('element name', '<?xml version="1.0"?><a~/>', RangeEnds());
        EveryForm('attribute name', '<?xml version="1.0"?><a b~="1"/>', RangeEnds());
        EveryForm('text', '<?xml version="1.0"?><a>x~y</a>', RangeEnds());
        EveryForm('with encoding', '<?xml version="1.0" encoding="utf-8"?><a>x~y</a>', RangeEnds());
        Observer.Expect('element name', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 24.'' at line 1 and position 24.|Xml:Xml] root=old');
        Observer.Expect('attribute name', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 26.'' at line 1 and position 26.|Xml:Xml] root=old');
        Observer.Expect('text', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 26.'' at line 1 and position 26.|Xml:Xml] root=old');
        Observer.Expect('with encoding', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 43.'' at line 1 and position 43.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_DocumentType_EveryForm()
    begin
        Initialize();
        EveryForm('after the name', '<!DOCTYPE a~><a/>', RangeEnds());
        EveryForm('before the name', '<!DOCTYPE ~a><a/>', RangeEnds());
        EveryForm('element after it', '<!DOCTYPE a><a~/>', RangeEnds());
        Observer.Expect('after the name', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''Expecting external ID, ''['' or ''>''. Line 1, position 12.'' at line 1 and position 12.|Xml:Xml] root=old');
        Observer.Expect('before the name', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''Name cannot begin with the ''<c>'' character, hexadecimal value <hex>. Line 1, position 11.'' at line 1 and position 11.|Xml:Xml] root=old');
        Observer.Expect('element after it', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 15.'' at line 1 and position 15.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_ElementText_EveryCharacter_EveryForm()
    begin
        Initialize();
        EveryForm('alone', '<a>~</a>', EveryForbidden());
        EveryForm('between letters', '<a>x~y</a>', EveryForbidden());
        Observer.Expect('alone', 'all 360, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 4.'' at line 1 and position 4.|Xml:Xml] root=old');
        Observer.Expect('between letters', 'all 360, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_ElementText_Places_EveryForm()
    begin
        Initialize();
        EveryForm('after a child', '<a><b/>~</a>', RangeEnds());
        EveryForm('between blanks', '<a> ~ </a>', RangeEnds());
        EveryForm('after an entity', '<a>&amp;~</a>', RangeEnds());
        EveryForm('end of text', '<a>x~', RangeEnds());
        EveryForm('twice', '<a>x~~</a>', RangeEnds());
        EveryForm('after a pair', '<a>\p~</a>', RangeEnds());
        Observer.Expect('after a child', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Expect('between blanks', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Expect('after an entity', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Expect('end of text', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Expect('twice', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Expect('after a pair', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_ElementText_Lines_EveryForm()
    begin
        Initialize();
        EveryForm('line feed', '<a>x\n~</a>', RangeEnds());
        EveryForm('CR LF', '<a>x\r\n~</a>', RangeEnds());
        EveryForm('lone CR', '<a>x\r~</a>', RangeEnds());
        EveryForm('only CR LF before', '<a>\r\n~</a>', RangeEnds());
        Observer.Expect('line feed', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 2, position 1.'' at line 2 and position 1.|Xml:Xml] root=old');
        Observer.Expect('CR LF', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 2, position 1.'' at line 2 and position 1.|Xml:Xml] root=old');
        Observer.Expect('lone CR', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 2, position 1.'' at line 2 and position 1.|Xml:Xml] root=old');
        Observer.Expect('only CR LF before', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 2, position 1.'' at line 2 and position 1.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_AttributeValue_EveryCharacter_EveryForm()
    begin
        Initialize();
        EveryForm('between letters', '<a b="x~y"/>', EveryForbidden());
        Observer.Expect('between letters', 'all 360, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_AttributeValue_Places_EveryForm()
    begin
        Initialize();
        EveryForm('alone', '<a b="~"/>', RangeEnds());
        EveryForm('second attribute', '<a b="1" c="x~"/>', RangeEnds());
        EveryForm('single quotes', '<a b=''x~''/>', RangeEnds());
        EveryForm('after an entity', '<a b="&amp;~"/>', RangeEnds());
        EveryForm('namespace', '<a xmlns="u~"/>', RangeEnds());
        EveryForm('namespace of a prefix', '<a xmlns:p="u~"/>', RangeEnds());
        EveryForm('end of text', '<a b="x~', RangeEnds());
        Observer.Expect('alone', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 7.'' at line 1 and position 7.|Xml:Xml] root=old');
        Observer.Expect('second attribute', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 14.'' at line 1 and position 14.|Xml:Xml] root=old');
        Observer.Expect('single quotes', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Expect('after an entity', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 12.'' at line 1 and position 12.|Xml:Xml] root=old');
        Observer.Expect('namespace', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 12.'' at line 1 and position 12.|Xml:Xml] root=old');
        Observer.Expect('namespace of a prefix', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 14.'' at line 1 and position 14.|Xml:Xml] root=old');
        Observer.Expect('end of text', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_AttributeValue_Lines_EveryForm()
    begin
        Initialize();
        EveryForm('line feed', '<a b="x\n~"/>', RangeEnds());
        EveryForm('CR LF', '<a b="x\r\n~"/>', RangeEnds());
        EveryForm('lone CR', '<a b="x\r~"/>', RangeEnds());
        EveryForm('tag on line 2', '<a\n b="~"/>', RangeEnds());
        Observer.Expect('line feed', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 2, position 1.'' at line 2 and position 1.|Xml:Xml] root=old');
        Observer.Expect('CR LF', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 2, position 1.'' at line 2 and position 1.|Xml:Xml] root=old');
        Observer.Expect('lone CR', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 2, position 1.'' at line 2 and position 1.|Xml:Xml] root=old');
        Observer.Expect('tag on line 2', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 2, position 5.'' at line 2 and position 5.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Comment_EveryCharacter_EveryForm()
    begin
        Initialize();
        EveryForm('between letters', '<a><!--x~y--></a>', EveryForbidden());
        Observer.Expect('between letters', 'all 360, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Comment_Places_EveryForm()
    begin
        Initialize();
        EveryForm('alone', '<a><!--~--></a>', RangeEnds());
        EveryForm('before the root', '<!--x~--><a/>', RangeEnds());
        EveryForm('after the root', '<a/><!--x~-->', RangeEnds());
        EveryForm('after a hyphen', '<a><!--x-~--></a>', RangeEnds());
        EveryForm('CR LF', '<a><!--x\r\n~--></a>', RangeEnds());
        Observer.Expect('alone', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Expect('before the root', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('after the root', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 10.'' at line 1 and position 10.|Xml:Xml] root=old');
        Observer.Expect('after a hyphen', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 10.'' at line 1 and position 10.|Xml:Xml] root=old');
        Observer.Expect('CR LF', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 2, position 1.'' at line 2 and position 1.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_CData_EveryCharacter_EveryForm()
    begin
        Initialize();
        EveryForm('between letters', '<a><![CDATA[x~y]]></a>', EveryForbidden());
        Observer.Expect('between letters', 'all 360, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 14.'' at line 1 and position 14.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_CData_Places_EveryForm()
    begin
        Initialize();
        EveryForm('alone', '<a><![CDATA[~]]></a>', RangeEnds());
        EveryForm('after a bracket', '<a><![CDATA[]~]]></a>', RangeEnds());
        EveryForm('CR LF', '<a><![CDATA[x\r\n~]]></a>', RangeEnds());
        Observer.Expect('alone', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 13.'' at line 1 and position 13.|Xml:Xml] root=old');
        Observer.Expect('after a bracket', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 14.'' at line 1 and position 14.|Xml:Xml] root=old');
        Observer.Expect('CR LF', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 2, position 1.'' at line 2 and position 1.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_ProcessingInstruction_EveryCharacter_EveryForm()
    begin
        Initialize();
        EveryForm('between letters', '<a><?t x~y?></a>', EveryForbidden());
        Observer.Expect('between letters', 'all 360, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_ProcessingInstruction_Places_EveryForm()
    begin
        Initialize();
        EveryForm('alone', '<a><?t ~?></a>', RangeEnds());
        EveryForm('before the root', '<?t x~?><a/>', RangeEnds());
        EveryForm('after the root', '<a/><?t x~?>', RangeEnds());
        EveryForm('CR LF', '<a><?t x\r\n~?></a>', RangeEnds());
        Observer.Expect('alone', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Expect('before the root', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('after the root', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 10.'' at line 1 and position 10.|Xml:Xml] root=old');
        Observer.Expect('CR LF', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 2, position 1.'' at line 2 and position 1.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_BeforeTheRoot_EveryCharacter_EveryForm()
    begin
        Initialize();
        EveryForm('first', '~<a/>', EveryForbidden());
        Observer.Expect('first', 'all 360, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_BeforeTheRoot_Places_EveryForm()
    begin
        Initialize();
        EveryForm('after a blank', ' ~<a/>', RangeEnds());
        EveryForm('after a line feed', '\n~<a/>', RangeEnds());
        EveryForm('after a comment', '<!--x-->~<a/>', RangeEnds());
        EveryForm('after a letter', 'x~<a/>', RangeEnds());
        EveryForm('only the character', '~', RangeEnds());
        Observer.Expect('after a blank', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 2.'' at line 1 and position 2.|Xml:Xml] root=old');
        Observer.Expect('after a line feed', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 2, position 1.'' at line 2 and position 1.|Xml:Xml] root=old');
        Observer.Expect('after a comment', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Expect('after a letter', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] root=old');
        Observer.Expect('only the character', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_AfterTheRoot_EveryCharacter_EveryForm()
    begin
        Initialize();
        EveryForm('last', '<a/>~', EveryForbidden());
        Observer.Expect('last', 'all 360, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_AfterTheRoot_Places_EveryForm()
    begin
        Initialize();
        EveryForm('after a blank', '<a/> ~', RangeEnds());
        EveryForm('after a line feed', '<a/>\n~', RangeEnds());
        EveryForm('after an open tag', '<a>x</a>~', RangeEnds());
        EveryForm('before a comment', '<a/>~<!--x-->', RangeEnds());
        Observer.Expect('after a blank', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('after a line feed', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 2, position 1.'' at line 2 and position 1.|Xml:Xml] root=old');
        Observer.Expect('after an open tag', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Expect('before a comment', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_TwoPlaces_EveryForm()
    begin
        Initialize();
        EveryForm('element name, then value', '<a~ b="~"/>', RangeEnds());
        EveryForm('value, then attribute name', '<a b="~" c~="1"/>', RangeEnds());
        EveryForm('text, then end tag', '<a>~</a~>', RangeEnds());
        Observer.Expect('element name, then value', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Expect('value, then attribute name', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 7.'' at line 1 and position 7.|Xml:Xml] root=old');
        Observer.Expect('text, then end tag', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 4.'' at line 1 and position 4.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_HalfPair_Names_EveryForm()
    begin
        Initialize();
        EveryForm('element name', '<a~/>', HalfPairs());
        EveryForm('attribute name', '<a b~="1"/>', HalfPairs());
        Observer.Expect('element name', 'characters 55296, forms 1,2,3,4,5,10: fails last=[The following exception was encountered when processing XML data: ''The ''<c>/'' character, hexadecimal value 0xFFFF242F, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old; characters 55296,57343, forms 6,7,8,9,11,12: fails last=[The following exception was encountered when processing XML data: ''The ''�'' character, hexadecimal value 0xFFFD, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old; characters 57343, forms 1,2,3,4,5,10: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Expect('attribute name', 'characters 55296,57343, forms 1,2,3,4,5,10: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old; characters 55296,57343, forms 6,7,8,9,11,12: fails last=[The following exception was encountered when processing XML data: ''''�'' is an unexpected token. The expected token is ''=''. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_HalfPair_Text_EveryForm()
    begin
        Initialize();
        EveryForm('text', '<a>x~y</a>', HalfPairs());
        EveryForm('end of the text', '<a>x~</a>', HalfPairs());
        Observer.Expect('text', 'characters 55296, forms 1,2,3,4,5,10: fails last=[The following exception was encountered when processing XML data: ''''y'', hexadecimal value 0x79, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old; characters 55296,57343, forms 6,8,11: ok last=[|] root=a; characters 55296,57343, forms 7,9,12: ok got=Yes last=[|] root=a; characters 57343, forms 1,2,3,4,5,10: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Expect('end of the text', 'characters 55296, forms 1,2,3,4,5,10: fails last=[The following exception was encountered when processing XML data: ''''<'', hexadecimal value 0x3C, is an invalid character. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old; characters 55296,57343, forms 6,8,11: ok last=[|] root=a; characters 55296,57343, forms 7,9,12: ok got=Yes last=[|] root=a; characters 57343, forms 1,2,3,4,5,10: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_HalfPair_Places_EveryForm()
    begin
        Initialize();
        EveryForm('attribute value', '<a b="x~y"/>', HalfPairs());
        EveryForm('comment', '<a><!--x~y--></a>', HalfPairs());
        Observer.Expect('attribute value', 'characters 55296, forms 1,2,3,4,5,10: fails last=[The following exception was encountered when processing XML data: ''''y'', hexadecimal value 0x79, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old; characters 55296,57343, forms 6,8,11: ok last=[|] root=a; characters 55296,57343, forms 7,9,12: ok got=Yes last=[|] root=a; characters 57343, forms 1,2,3,4,5,10: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] root=old');
        Observer.Expect('comment', 'characters 55296, forms 1,2,3,4,5,10: fails last=[The following exception was encountered when processing XML data: ''''y'', hexadecimal value 0x79, is an invalid character. Line 1, position 10.'' at line 1 and position 10.|Xml:Xml] root=old; characters 55296,57343, forms 6,8,11: ok last=[|] root=a; characters 55296,57343, forms 7,9,12: ok got=Yes last=[|] root=a; characters 57343, forms 1,2,3,4,5,10: fails last=[The following exception was encountered when processing XML data: ''''<c>'', hexadecimal value <hex>, is an invalid character. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_InStream_Utf16()
    begin
        Initialize();
        OtherStreams(1);
        Observer.Expect('element name', 'Yes got=No last=[The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml]');
        Observer.Expect('attribute name', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\u0001'' is an unexpected token. The expected token is ''=''. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml]');
        Observer.Expect('text', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml]');
        Observer.Expect('text 65534', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml]');
        Observer.Expect('attribute value', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml]');
        Observer.Expect('before the root', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml]');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_InStream_ByteOrderMark()
    begin
        Initialize();
        OtherStreams(2);
        Observer.Expect('element name', 'Yes got=No last=[The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml]');
        Observer.Expect('attribute name', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\u0001'' is an unexpected token. The expected token is ''=''. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml]');
        Observer.Expect('text', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml]');
        Observer.Expect('text 65534', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml]');
        Observer.Expect('attribute value', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml]');
        Observer.Expect('before the root', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml]');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_InStream_WindowsInStream()
    begin
        Initialize();
        OtherStreams(3);
        Observer.Expect('element name', 'Yes got=No last=[The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml]');
        Observer.Expect('attribute name', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\u0001'' is an unexpected token. The expected token is ''=''. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml]');
        Observer.Expect('text', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml]');
        Observer.Expect('text 65534', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml]');
        Observer.Expect('attribute value', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml]');
        Observer.Expect('before the root', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml]');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_InStream_AfterReadText()
    begin
        Initialize();
        OtherStreams(4);
        Observer.Expect('element name', 'Yes got=No last=[The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml]');
        Observer.Expect('attribute name', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\u0001'' is an unexpected token. The expected token is ''=''. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml]');
        Observer.Expect('text', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml]');
        Observer.Expect('text 65534', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml]');
        Observer.Expect('attribute value', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml]');
        Observer.Expect('before the root', 'Yes got=No last=[The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml]');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_ElementName_Lengths_EveryForm()
    begin
        Initialize();
        EveryForm('1 letter', '<a~/>', RangeEnds());
        EveryForm('2 letters', '<ab~/>', RangeEnds());
        EveryForm('8 letters', '<Customer~/>', RangeEnds());
        EveryForm('20 letters', '<abcdefghijklmnopqrst~/>', RangeEnds());
        Observer.Expect('1 letter', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Expect('2 letters', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 4.'' at line 1 and position 4.|Xml:Xml] root=old');
        Observer.Expect('8 letters', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 10.'' at line 1 and position 10.|Xml:Xml] root=old');
        Observer.Expect('20 letters', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 22.'' at line 1 and position 22.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_ElementName_LettersAfter_EveryForm()
    begin
        Initialize();
        EveryForm('1, then 1', '<a~b/>', RangeEnds());
        EveryForm('1, then 20', '<a~abcdefghijklmnopqrst/>', RangeEnds());
        EveryForm('8, then 4', '<Customer~Name/>', RangeEnds());
        EveryForm('20, then 1', '<abcdefghijklmnopqrst~b/>', RangeEnds());
        EveryForm('20, then 20', '<abcdefghijklmnopqrst~abcdefghijklmnopqrst/>', RangeEnds());
        Observer.Expect('1, then 1', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Expect('1, then 20', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.|Xml:Xml] root=old');
        Observer.Expect('8, then 4', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 10.'' at line 1 and position 10.|Xml:Xml] root=old');
        Observer.Expect('20, then 1', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 22.'' at line 1 and position 22.|Xml:Xml] root=old');
        Observer.Expect('20, then 20', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''The ''<c>'' character, hexadecimal value <hex>, cannot be included in a name. Line 1, position 22.'' at line 1 and position 22.|Xml:Xml] root=old');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_AttributeName_Lengths_EveryForm()
    begin
        Initialize();
        EveryForm('1, then 2', '<a bc~="1"/>', RangeEnds());
        EveryForm('1, then 20', '<a abcdefghijklmnopqrst~="1"/>', RangeEnds());
        EveryForm('2, then 1', '<ab c~="1"/>', RangeEnds());
        EveryForm('8, then 2', '<Customer No~="1"/>', RangeEnds());
        EveryForm('8, then 20', '<Customer abcdefghijklmnopqrst~="1"/>', RangeEnds());
        EveryForm('20, then 2', '<abcdefghijklmnopqrst No~="1"/>', RangeEnds());
        Observer.Expect('1, then 2', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('1, then 20', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 24.'' at line 1 and position 24.|Xml:Xml] root=old');
        Observer.Expect('2, then 1', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] root=old');
        Observer.Expect('8, then 2', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 13.'' at line 1 and position 13.|Xml:Xml] root=old');
        Observer.Expect('8, then 20', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 31.'' at line 1 and position 31.|Xml:Xml] root=old');
        Observer.Expect('20, then 2', 'all 108, every form: fails last=[The following exception was encountered when processing XML data: ''''<c>'' is an unexpected token. The expected token is ''=''. Line 1, position 25.'' at line 1 and position 25.|Xml:Xml] root=old');
        Observer.Verify();
    end;
}
