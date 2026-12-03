// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Xml Invalid Chars Helper (96920)
// Probe: measured on local BC 27.5, 28.5 and 29.0 service tiers (al-runner issue 10199); every literal asserted below is what those tiers produced. The corpus CI matrix checks the same versions.
// Facts: XmlDocument.ReadFrom of a forbidden character, as a character reference (&#1; &#x1; &#x1F; &#xFFFE; &#xD800;) or raw (U+0001, U+FFFE, lone surrogate) in element text, attribute value, comment, CDATA, processing instruction or name: the used form returns false and sets the last error, the statement form raises code Xml:Xml with the .NET reader text and position. &#9; &#x7F; &#x85; and raw U+007F / U+0085 read and write back. The same with XmlReadOptions PreserveWhitespace and ReadFrom(InStream).
// BC versions: 27.5, 28.5, 29.0

codeunit 96925 "Xml Invalid Chars Read"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "Xml Invalid Chars Helper";
        Observer: Codeunit "Probe Observer";

    [TryFunction]
    local procedure TryRead(Form: Integer; Src: Text; var Doc: XmlDocument)
    var
        Opt: XmlReadOptions;
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        case Form of
            1:
                XmlDocument.ReadFrom(Src, Doc);
            2:
                begin
                    Opt.PreserveWhitespace(true);
                    XmlDocument.ReadFrom(Src, Opt, Doc);
                end;
            3:
                begin
                    TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
                    OutS.WriteText(Src);
                    TempBlob.CreateInStream(InS, TextEncoding::UTF8);
                    XmlDocument.ReadFrom(InS, Doc);
                end;
        end;
    end;

    [TryFunction]
    local procedure TryWriteDoc(Doc: XmlDocument; var Result: Text)
    begin
        Doc.WriteTo(Result);
    end;

    local procedure AfterRead(Doc: XmlDocument): Text
    var
        Root: XmlElement;
        Result: Text;
    begin
        if not Doc.GetRoot(Root) then
            exit('noroot');
        if not TryWriteDoc(Doc, Result) then
            exit('innertext=' + Helper.Esc(Root.InnerText()) + ' write code=' + GetLastErrorCode() + ' text=' + Helper.Esc(GetLastErrorText()));
        exit('innertext=' + Helper.Esc(Root.InnerText()) + ' ok ' + Helper.Esc(Result));
    end;

    // Statement form: the error ReadFrom raises, or what the read document holds and writes.
    local procedure Stmt(Form: Integer; Src: Text): Text
    var
        Doc: XmlDocument;
    begin
        ClearLastError();
        if not TryRead(Form, Src, Doc) then
            exit('error code=' + GetLastErrorCode() + ' text=' + Helper.Esc(GetLastErrorText()));
        exit(AfterRead(Doc));
    end;

    // Used form: the Boolean ReadFrom returns, then the last error (if any) and the document.
    local procedure Used(Src: Text): Text
    var
        Doc: XmlDocument;
        Ok: Boolean;
        Err: Text;
    begin
        ClearLastError();
        Ok := XmlDocument.ReadFrom(Src, Doc);
        Err := 'lasterror code=' + GetLastErrorCode() + ' text=' + Helper.Esc(GetLastErrorText());
        if not Ok then
            exit('No ' + Err);
        exit('Yes ' + Err + ' ' + AfterRead(Doc));
    end;

    local procedure Both(Name: Text; Src: Text)
    begin
        Observer.Observe(Name + '_used', Used(Src));
        Observer.Observe(Name + '_stmt', Stmt(1, Src));
    end;

    local procedure C(Code: Integer): Text
    begin
        exit(Helper.Ch(Code));
    end;

    [Test]
    procedure ReadFrom_CharReference_Disallowed()
    begin
        Both('dec1', '<a>x&#1;y</a>');
        Both('hex1', '<a>x&#x1;y</a>');
        Both('hex1F', '<a>x&#x1F;y</a>');
        Both('hexFFFE', '<a>x&#xFFFE;y</a>');
        Both('hexD800', '<a>x&#xD800;y</a>');
        Observer.Expect('dec1_used', 'No lasterror code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 7.'' at line 1 and position 7.');
        Observer.Expect('dec1_stmt', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 7.'' at line 1 and position 7.');
        Observer.Expect('hex1_used', 'No lasterror code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 8.'' at line 1 and position 8.');
        Observer.Expect('hex1_stmt', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 8.'' at line 1 and position 8.');
        Observer.Expect('hex1F_used', 'No lasterror code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u001F'', hexadecimal value 0x1F, is an invalid character. Line 1, position 8.'' at line 1 and position 8.');
        Observer.Expect('hex1F_stmt', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u001F'', hexadecimal value 0x1F, is an invalid character. Line 1, position 8.'' at line 1 and position 8.');
        Observer.Expect('hexFFFE_used', 'No lasterror code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 8.'' at line 1 and position 8.');
        Observer.Expect('hexFFFE_stmt', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 8.'' at line 1 and position 8.');
        Observer.Expect('hexD800_used', 'No lasterror code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\uD800'', hexadecimal value 0xD800, is an invalid character. Line 1, position 8.'' at line 1 and position 8.');
        Observer.Expect('hexD800_stmt', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\uD800'', hexadecimal value 0xD800, is an invalid character. Line 1, position 8.'' at line 1 and position 8.');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_CharReference_Allowed()
    begin
        Both('dec9', '<a>x&#9;y</a>');
        Both('hex7F', '<a>x&#x7F;y</a>');
        Both('hex85', '<a>x&#x85;y</a>');
        Both('attr_dec1', '<a b="x&#1;y"/>');
        Observer.Expect('dec9_used', 'Yes lasterror code= text= innertext=x\u0009y ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u0009y</a>');
        Observer.Expect('dec9_stmt', 'innertext=x\u0009y ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u0009y</a>');
        Observer.Expect('hex7F_used', 'Yes lasterror code= text= innertext=x\u007Fy ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u007Fy</a>');
        Observer.Expect('hex7F_stmt', 'innertext=x\u007Fy ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u007Fy</a>');
        Observer.Expect('hex85_used', 'Yes lasterror code= text= innertext=x\u0085y ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u0085y</a>');
        Observer.Expect('hex85_stmt', 'innertext=x\u0085y ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u0085y</a>');
        Observer.Expect('attr_dec1_used', 'No lasterror code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 10.'' at line 1 and position 10.');
        Observer.Expect('attr_dec1_stmt', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 10.'' at line 1 and position 10.');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_RawChar_ElementText()
    begin
        Both('raw1', '<a>x' + C(1) + 'y</a>');
        Both('raw7F', '<a>x' + C(127) + 'y</a>');
        Both('raw85', '<a>x' + C(133) + 'y</a>');
        Both('rawFFFE', '<a>x' + C(65534) + 'y</a>');
        Both('rawD800', '<a>x' + C(55296) + 'y</a>');
        Observer.Expect('raw1_used', 'No lasterror code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 5.'' at line 1 and position 5.');
        Observer.Expect('raw1_stmt', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 5.'' at line 1 and position 5.');
        Observer.Expect('raw7F_used', 'Yes lasterror code= text= innertext=x\u007Fy ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u007Fy</a>');
        Observer.Expect('raw7F_stmt', 'innertext=x\u007Fy ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u007Fy</a>');
        Observer.Expect('raw85_used', 'Yes lasterror code= text= innertext=x\u0085y ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u0085y</a>');
        Observer.Expect('raw85_stmt', 'innertext=x\u0085y ok <?xml version="1.0" encoding="utf-16"?>\u000D\u000A<a>x\u0085y</a>');
        Observer.Expect('rawFFFE_used', 'No lasterror code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 5.'' at line 1 and position 5.');
        Observer.Expect('rawFFFE_stmt', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\uFFFE'', hexadecimal value 0xFFFE, is an invalid character. Line 1, position 5.'' at line 1 and position 5.');
        Observer.Expect('rawD800_used', 'No lasterror code=Xml:Xml text=The following exception was encountered when processing XML data: ''''y'', hexadecimal value 0x79, is an invalid character. Line 1, position 6.'' at line 1 and position 6.');
        Observer.Expect('rawD800_stmt', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''''y'', hexadecimal value 0x79, is an invalid character. Line 1, position 6.'' at line 1 and position 6.');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_RawChar1_OtherPlaces()
    begin
        Both('attr', '<a b="x' + C(1) + 'y"/>');
        Both('comment', '<a><!--x' + C(1) + 'y--></a>');
        Both('cdata', '<a><![CDATA[x' + C(1) + 'y]]></a>');
        Both('pi', '<a><?t x' + C(1) + 'y?></a>');
        Both('name', '<a' + C(1) + 'b/>');
        Observer.Expect('attr_used', 'No lasterror code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 8.'' at line 1 and position 8.');
        Observer.Expect('attr_stmt', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 8.'' at line 1 and position 8.');
        Observer.Expect('comment_used', 'No lasterror code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 9.'' at line 1 and position 9.');
        Observer.Expect('comment_stmt', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 9.'' at line 1 and position 9.');
        Observer.Expect('cdata_used', 'No lasterror code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 14.'' at line 1 and position 14.');
        Observer.Expect('cdata_stmt', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 14.'' at line 1 and position 14.');
        Observer.Expect('pi_used', 'No lasterror code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 9.'' at line 1 and position 9.');
        Observer.Expect('pi_stmt', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 9.'' at line 1 and position 9.');
        Observer.Expect('name_used', 'No lasterror code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.');
        Observer.Expect('name_stmt', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name. Line 1, position 3.'' at line 1 and position 3.');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Options_And_InStream()
    begin
        Observer.Observe('opt_dec1', Stmt(2, '<a>x&#1;y</a>'));
        Observer.Observe('opt_raw1', Stmt(2, '<a>x' + C(1) + 'y</a>'));
        Observer.Observe('instream_dec1', Stmt(3, '<a>x&#1;y</a>'));
        Observer.Observe('instream_raw1', Stmt(3, '<a>x' + C(1) + 'y</a>'));
        Observer.Expect('opt_dec1', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 7.'' at line 1 and position 7.');
        Observer.Expect('opt_raw1', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 5.'' at line 1 and position 5.');
        Observer.Expect('instream_dec1', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 7.'' at line 1 and position 7.');
        Observer.Expect('instream_raw1', 'error code=Xml:Xml text=The following exception was encountered when processing XML data: ''''\u0001'', hexadecimal value 0x01, is an invalid character. Line 1, position 5.'' at line 1 and position 5.');
        Observer.Verify();
    end;
}
