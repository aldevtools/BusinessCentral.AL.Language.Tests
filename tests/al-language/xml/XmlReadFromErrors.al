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
    // 6 Stream statement, 7 Stream Boolean, 8 Stream options statement, 9 Stream options Boolean.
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
        end;
        if Ok then
            Result := 'ok'
        else
            Result := 'error';
        if Form in [2, 4, 7, 9] then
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
}
