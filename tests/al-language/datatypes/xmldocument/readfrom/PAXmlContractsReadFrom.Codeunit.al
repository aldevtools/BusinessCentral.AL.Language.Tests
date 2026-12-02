// Observe-only probes (writer A). Rows: XML WriteTo shape, whitespace, adjacent text, add parent copy/share, root/parent,
// XPath, ReadFrom invalid, DocumentType, ReadFrom(InStream).
codeunit 57063 "PA Xml Contracts ReadFrom"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReadFrom_Invalid_ResultUsed()
    var
        O: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Inputs: List of [Text];
        T: Text;
    begin
        Inputs.Add('');
        Inputs.Add('<');
        Inputs.Add('<a>');
        Inputs.Add('<a></b>');
        Inputs.Add('<a b=1/>');
        Inputs.Add('text only');
        Inputs.Add('<a/><b/>');
        Inputs.Add('<?xml version="1.0"?>');
        Inputs.Add('<a>&bogus;</a>');
        Inputs.Add('<a b="1" b="2"/>');
        Inputs.Add('<a xmlns:p="urn:p"><q:x/></a>');
        Inputs.Add('<a><!-- unterminated</a>');
        Inputs.Add('  <a/>');
        Inputs.Add('<a/>  trailing');
        Inputs.Add('<?xml version="9.9"?><a/>');
        Inputs.Add('<?xml version="1.0" encoding="nonsense"?><a/>');
        foreach T in Inputs do
            O.Observe('readfrom_bool_[' + T + ']', Format(XmlDocument.ReadFrom(T, Doc)));
        O.Expect('readfrom_bool_[]', 'No');
        O.Expect('readfrom_bool_[<]', 'No');
        O.Expect('readfrom_bool_[<a>]', 'No');
        O.Expect('readfrom_bool_[<a></b>]', 'No');
        O.Expect('readfrom_bool_[<a b=1/>]', 'No');
        O.Expect('readfrom_bool_[text only]', 'No');
        O.Expect('readfrom_bool_[<a/><b/>]', 'No');
        O.Expect('readfrom_bool_[<?xml version="1.0"?>]', 'No');
        O.Expect('readfrom_bool_[<a>&bogus;</a>]', 'No');
        O.Expect('readfrom_bool_[<a b="1" b="2"/>]', 'No');
        O.Expect('readfrom_bool_[<a xmlns:p="urn:p"><q:x/></a>]', 'No');
        O.Expect('readfrom_bool_[<a><!-- unterminated</a>]', 'No');
        O.Expect('readfrom_bool_[  <a/>]', 'Yes');
        O.Expect('readfrom_bool_[<a/>  trailing]', 'No');
        O.Expect('readfrom_bool_[<?xml version="9.9"?><a/>]', 'No');
        O.Expect('readfrom_bool_[<?xml version="1.0" encoding="nonsense"?><a/>]', 'Yes');
        O.Verify();
    end;

    [Test]
    procedure ReadFrom_Invalid_Statement()
    var
        O: Codeunit "Probe Observer";
        Inputs: List of [Text];
        T: Text;
    begin
        Inputs.Add('');
        Inputs.Add('<');
        Inputs.Add('<a>');
        Inputs.Add('<a></b>');
        Inputs.Add('<a b=1/>');
        Inputs.Add('text only');
        Inputs.Add('<a/><b/>');
        Inputs.Add('<?xml version="1.0"?>');
        Inputs.Add('<a>&bogus;</a>');
        Inputs.Add('<a b="1" b="2"/>');
        Inputs.Add('<a><!-- unterminated</a>');
        Inputs.Add('<a/>  trailing');
        foreach T in Inputs do
            O.Observe('readfrom_stmt_[' + T + ']', ReadStatement(T));
        O.Expect('readfrom_stmt_[]', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0. /Xml:Xml');
        O.Expect('readfrom_stmt_[<]', 'The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1. /Xml:Xml');
        O.Expect('readfrom_stmt_[<a>]', 'The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1. /Xml:Xml');
        O.Expect('readfrom_stmt_[<a></b>]', 'The following exception was encountered when processing XML data: ''The ''a'' start tag on line 1 position 2 does not match the end tag of ''b''. Line 1, position 6.'' at line 1 and position 6. /Xml:Xml');
        O.Expect('readfrom_stmt_[<a b=1/>]', 'The following exception was encountered when processing XML data: ''''1'' is an unexpected token. The expected token is ''"'' or ''''''. Line 1, position 6.'' at line 1 and position 6. /Xml:Xml');
        O.Expect('readfrom_stmt_[text only]', 'The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1. /Xml:Xml');
        O.Expect('readfrom_stmt_[<a/><b/>]', 'The following exception was encountered when processing XML data: ''There are multiple root elements. Line 1, position 6.'' at line 1 and position 6. /Xml:Xml');
        O.Expect('readfrom_stmt_[<?xml version="1.0"?>]', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0. /Xml:Xml');
        O.Expect('readfrom_stmt_[<a>&bogus;</a>]', 'The following exception was encountered when processing XML data: ''Reference to undeclared entity ''bogus''. Line 1, position 5.'' at line 1 and position 5. /Xml:Xml');
        O.Expect('readfrom_stmt_[<a b="1" b="2"/>]', 'The following exception was encountered when processing XML data: ''''b'' is a duplicate attribute name. Line 1, position 10.'' at line 1 and position 10. /Xml:Xml');
        O.Expect('readfrom_stmt_[<a><!-- unterminated</a>]', 'The following exception was encountered when processing XML data: ''Unexpected end of file while parsing Comment has occurred. Line 1, position 25.'' at line 1 and position 25. /Xml:Xml');
        O.Expect('readfrom_stmt_[<a/>  trailing]', 'The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 7.'' at line 1 and position 7. /Xml:Xml');
        O.Verify();
    end;





    local procedure ReadStatement(T: Text): Text
    var
        Doc: XmlDocument;
    begin
        ClearLastError();
        asserterror XmlDocument.ReadFrom(T, Doc);
        exit(GetLastErrorText() + ' /' + GetLastErrorCode());
    end;

    [Test]
    procedure ReadFrom_Stream_Encodings()
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('utf8_no_bom', ReadStream(1));
        O.Observe('utf8_with_bom', ReadStream(2));
        O.Observe('utf16_text', ReadStream(3));
        O.Observe('latin1_bytes_declared_utf8', ReadStream(4));
        O.Observe('empty_stream', ReadStream(5));
        O.Observe('utf8_umlaut_content', ReadStream(6));
        O.Expect('utf8_no_bom', 'ok=Yes eos=No root=a text=x');
        O.Expect('utf8_with_bom', 'ok=Yes eos=No root=a text=x');
        O.Expect('utf16_text', 'ok=Yes eos=No root=a text=x');
        O.Expect('latin1_bytes_declared_utf8', 'ok=No eos=No');
        O.Expect('empty_stream', 'ok=No eos=Yes');
        O.Expect('utf8_umlaut_content', 'ok=Yes eos=No root=a text=äö€');
        O.Verify();
    end;

    local procedure ReadStream(Kind: Integer): Text
    var
        Blob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Doc: XmlDocument;
        Root: XmlElement;
        Ok: Boolean;
        Res: Text;
        B: Byte;
    begin
        case Kind of
            1:
                begin
                    Blob.CreateOutStream(OutS, TextEncoding::UTF8);
                    OutS.WriteText('<a>x</a>');
                end;
            2:
                begin
                    Blob.CreateOutStream(OutS);
                    B := 239;
                    OutS.Write(B);
                end;
            3:
                begin
                    Blob.CreateOutStream(OutS, TextEncoding::UTF16);
                    OutS.WriteText('<a>x</a>');
                end;
            4:
                begin
                    Blob.CreateOutStream(OutS, TextEncoding::Windows);
                    OutS.WriteText('<a>' + 'ä' + '</a>');
                end;
            5:
                Blob.CreateOutStream(OutS);
            6:
                begin
                    Blob.CreateOutStream(OutS, TextEncoding::UTF8);
                    OutS.WriteText('<a>äö€</a>');
                end;
        end;
        if Kind = 2 then begin
            B := 187;
            OutS.Write(B);
            B := 191;
            OutS.Write(B);
            OutS.WriteText('<a>x</a>');
        end;
        Blob.CreateInStream(InS);
        if not TryReadDoc(InS, Doc, Ok) then
            exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
        Res := 'ok=' + Format(Ok) + ' eos=' + Format(InS.EOS());
        if Ok then begin
            Doc.GetRoot(Root);
            Res += ' root=' + Root.Name() + ' text=' + Root.InnerText();
        end;
        exit(Res);
    end;

    [TryFunction]
    local procedure TryReadDoc(InS: InStream; var Doc: XmlDocument; var Ok: Boolean)
    begin
        Ok := XmlDocument.ReadFrom(InS, Doc);
    end;
}
