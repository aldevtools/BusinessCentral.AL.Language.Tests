// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-readfrom-instream-xmldocument-method
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"; codeunit 77589 "XML StreamState Bytes" (XmlStreamBytes.al).
// Probe (al-runner issues 10094, 10084), written against BC 29.0, 28.5 and 27.5 (same values on all three):
//   XmlDocument.ReadFrom(InStream) over the same bytes read through each InStream encoding (default, Windows, MSDos, UTF8,
//   UTF16), without and with XmlReadOptions. Bytes: UTF-8 BOM, BOM plus a utf-8 declaration, a utf-8 declaration, an
//   iso-8859-1 declaration with byte E9, plain UTF-8, plain byte E9, ASCII. Each cell records the result, the char codes of
//   the root text or the error text and code, and Position and EOS of the stream after the call.
//   Facts: the InStream encoding does not change the result; the XML parser decodes the bytes itself (BOM, declaration,
//   else UTF-8). A plain E9 byte without a declaration fails with "Invalid character in the given encoding" (Xml:Xml).
//   After a successful ReadFrom the stream reports Position 1 and EOS No.
// BC versions: 27, 28, 29
codeunit 77582 "XML ReadFrom Encodings"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Bytes: Codeunit "XML StreamState Bytes";

    // One stream per InStream encoding over the same bytes; the value form, without and with XmlReadOptions.
    local procedure Run(Hex: Text; WithOptions: Boolean)
    begin
        Cell('default', Hex, 0, WithOptions);
        Cell('windows', Hex, 1, WithOptions);
        Cell('msdos', Hex, 2, WithOptions);
        Cell('utf8', Hex, 3, WithOptions);
        Cell('utf16', Hex, 4, WithOptions);
    end;

    local procedure Cell(Name: Text; Hex: Text; Enc: Integer; WithOptions: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Doc: XmlDocument;
        Root: XmlElement;
        Options: XmlReadOptions;
        Ok: Boolean;
        S: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        Bytes.WriteHex(Hex, OutS);
        case Enc of
            0:
                TempBlob.CreateInStream(InS);
            1:
                TempBlob.CreateInStream(InS, TextEncoding::Windows);
            2:
                TempBlob.CreateInStream(InS, TextEncoding::MSDos);
            3:
                TempBlob.CreateInStream(InS, TextEncoding::UTF8);
            4:
                TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        end;
        ClearLastError();
        if WithOptions then
            Ok := XmlDocument.ReadFrom(InS, Options, Doc)
        else
            Ok := XmlDocument.ReadFrom(InS, Doc);
        if Ok then begin
            if Doc.GetRoot(Root) then
                S := 'ok ' + Root.Name() + '=' + Bytes.Codes(Root.InnerText())
            else
                S := 'ok no root';
        end else
            S := 'E[' + GetLastErrorText() + '|' + GetLastErrorCode() + ']';
        S += ' pos=' + Format(InS.Position()) + ' eos=' + Format(InS.EOS());
        ClearLastError();
        Observer.Observe(Name, S);
    end;

    [Test]
    procedure Utf8Bom_NoDeclaration()
    begin
        // BOM <r>a U+00E9 </r>
        Run('EFBBBF' + Bytes.Ascii('<r>a') + 'C3A9' + Bytes.Ascii('</r>'), false);
        Observer.Expect('default', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('windows', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('msdos', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf8', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf16', 'ok r=97,233 pos=1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8Bom_NoDeclaration_Options()
    begin
        // BOM <r>a U+00E9 </r>
        Run('EFBBBF' + Bytes.Ascii('<r>a') + 'C3A9' + Bytes.Ascii('</r>'), true);
        Observer.Expect('default', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('windows', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('msdos', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf8', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf16', 'ok r=97,233 pos=1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8Bom_Utf8Declaration()
    begin
        Run('EFBBBF' + Bytes.Ascii('<?xml version="1.0" encoding="utf-8"?><r>a') + 'C3A9' + Bytes.Ascii('</r>'), false);
        Observer.Expect('default', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('windows', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('msdos', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf8', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf16', 'ok r=97,233 pos=1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8Bom_Utf8Declaration_Options()
    begin
        Run('EFBBBF' + Bytes.Ascii('<?xml version="1.0" encoding="utf-8"?><r>a') + 'C3A9' + Bytes.Ascii('</r>'), true);
        Observer.Expect('default', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('windows', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('msdos', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf8', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf16', 'ok r=97,233 pos=1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure NoBom_Utf8Declaration()
    begin
        Run(Bytes.Ascii('<?xml version="1.0" encoding="utf-8"?><r>a') + 'C3A9' + Bytes.Ascii('</r>'), false);
        Observer.Expect('default', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('windows', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('msdos', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf8', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf16', 'ok r=97,233 pos=1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure NoBom_Utf8Declaration_Options()
    begin
        Run(Bytes.Ascii('<?xml version="1.0" encoding="utf-8"?><r>a') + 'C3A9' + Bytes.Ascii('</r>'), true);
        Observer.Expect('default', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('windows', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('msdos', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf8', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf16', 'ok r=97,233 pos=1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure NoBom_Latin1Declaration()
    begin
        Run(Bytes.Ascii('<?xml version="1.0" encoding="iso-8859-1"?><r>a') + 'E9' + Bytes.Ascii('</r>'), false);
        Observer.Expect('default', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('windows', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('msdos', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf8', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf16', 'ok r=97,233 pos=1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure NoBom_Latin1Declaration_Options()
    begin
        Run(Bytes.Ascii('<?xml version="1.0" encoding="iso-8859-1"?><r>a') + 'E9' + Bytes.Ascii('</r>'), true);
        Observer.Expect('default', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('windows', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('msdos', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf8', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf16', 'ok r=97,233 pos=1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure NoBom_NoDeclaration_Utf8Bytes()
    begin
        Run(Bytes.Ascii('<r>a') + 'C3A9' + Bytes.Ascii('</r>'), false);
        Observer.Expect('default', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('windows', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('msdos', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf8', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf16', 'ok r=97,233 pos=1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure NoBom_NoDeclaration_Utf8Bytes_Options()
    begin
        Run(Bytes.Ascii('<r>a') + 'C3A9' + Bytes.Ascii('</r>'), true);
        Observer.Expect('default', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('windows', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('msdos', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf8', 'ok r=97,233 pos=1 eos=No');
        Observer.Expect('utf16', 'ok r=97,233 pos=1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure NoBom_NoDeclaration_Latin1Byte()
    begin
        Run(Bytes.Ascii('<r>a') + 'E9' + Bytes.Ascii('</r>'), false);
        Observer.Expect('default', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('windows', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('msdos', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('utf8', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('utf16', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] pos=1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure NoBom_NoDeclaration_Latin1Byte_Options()
    begin
        Run(Bytes.Ascii('<r>a') + 'E9' + Bytes.Ascii('</r>'), true);
        Observer.Expect('default', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('windows', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('msdos', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('utf8', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('utf16', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] pos=1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure NoBom_NoDeclaration_Ascii()
    begin
        Run(Bytes.Ascii('<r>ab</r>'), false);
        Observer.Expect('default', 'ok r=97,98 pos=1 eos=No');
        Observer.Expect('windows', 'ok r=97,98 pos=1 eos=No');
        Observer.Expect('msdos', 'ok r=97,98 pos=1 eos=No');
        Observer.Expect('utf8', 'ok r=97,98 pos=1 eos=No');
        Observer.Expect('utf16', 'ok r=97,98 pos=1 eos=No');
        Observer.Verify();
    end;

    [Test]
    procedure NoBom_NoDeclaration_Ascii_Options()
    begin
        Run(Bytes.Ascii('<r>ab</r>'), true);
        Observer.Expect('default', 'ok r=97,98 pos=1 eos=No');
        Observer.Expect('windows', 'ok r=97,98 pos=1 eos=No');
        Observer.Expect('msdos', 'ok r=97,98 pos=1 eos=No');
        Observer.Expect('utf8', 'ok r=97,98 pos=1 eos=No');
        Observer.Expect('utf16', 'ok r=97,98 pos=1 eos=No');
        Observer.Verify();
    end;
}
