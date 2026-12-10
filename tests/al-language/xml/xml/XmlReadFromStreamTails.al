// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-readfrom-instream-xmldocument-method
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"; codeunit 77589 "XML StreamState Bytes" (XmlStreamBytes.al).
// Probe (al-runner issue 10123, review of the runner change for 10094), written against BC 29.0, 28.5 and 27.5:
//   - XmlDocument.ReadFrom(InStream) over 'x' or 'x<r>' followed by the byte E9 (not valid UTF-8) and different tails (the leads that
//     XmlReadFromStreamBeforeE9.al measures with one tail each).
//   - XmlDocument.ReadFrom(InStream) over a document that declares iso-8859-1 and holds bytes that are also valid UTF-8 (C3 A9, E2 82 AC).
//   Each cell records the value form (result, char codes of the root text or of attribute a, or the error text and code, Position and
//   EOS), then the value form with XmlReadOptions and the statement form (inside a TryFunction) as "same" when equal to the value form.
//   Facts: with the lead 'x' or 'x<r>' before E9 every tail gives "Data at the root level is invalid. Line 1, position 1." (position 2
//   with a leading space): the syntax error comes before the byte. A document that declares iso-8859-1 is read as Latin-1 also when its
//   bytes are valid UTF-8 (C3 A9 gives U+00C3 U+00A9, E2 82 AC three characters), with an upper case name, single quotes, a line break
//   after the declaration and a UTF-8 BOM before it. The XmlReadOptions and the statement forms give the same results.
// BC versions: 27, 28, 29
codeunit 77595 "XML ReadFrom E9 Tails Latin1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Bytes: Codeunit "XML StreamState Bytes";

    local procedure Cell(Name: Text; Hex: Text)
    var
        First: Text;
        S: Text;
        Pass: Integer;
    begin
        for Pass := 1 to 3 do begin
            S := Read(Hex, Pass);
            if Pass = 1 then begin
                First := S;
                Observer.Observe(Name, S);
            end else
                if S = First then
                    Observer.Observe(Name + ' ' + Format(Pass), 'same')
                else
                    Observer.Observe(Name + ' ' + Format(Pass), S);
        end;
    end;

    // Pass 1: Ok := XmlDocument.ReadFrom(InS, Doc); 2: with XmlReadOptions; 3: the statement form inside a TryFunction.
    local procedure Read(Hex: Text; Pass: Integer): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Doc: XmlDocument;
        Root: XmlElement;
        Attr: XmlAttribute;
        Options: XmlReadOptions;
        Ok: Boolean;
        S: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        Bytes.WriteHex(Hex, OutS);
        TempBlob.CreateInStream(InS);
        ClearLastError();
        case Pass of
            1:
                Ok := XmlDocument.ReadFrom(InS, Doc);
            2:
                Ok := XmlDocument.ReadFrom(InS, Options, Doc);
            3:
                Ok := TryRead(InS, Doc);
        end;
        if Ok then begin
            if Doc.GetRoot(Root) then begin
                S := 'ok ' + Root.Name() + '=' + Bytes.Codes(Root.InnerText());
                if Root.Attributes().Get('a', Attr) then
                    S += ' a=' + Bytes.Codes(Attr.Value());
            end else
                S := 'ok no root';
        end else
            S := 'E[' + GetLastErrorText() + '|' + GetLastErrorCode() + ']';
        S += ' pos=' + Format(InS.Position()) + ' eos=' + Format(InS.EOS());
        ClearLastError();
        exit(S);
    end;

    [TryFunction]
    local procedure TryRead(var InS: InStream; var Doc: XmlDocument)
    begin
        XmlDocument.ReadFrom(InS, Doc);
    end;

    [Test]
    procedure E9_X_Tails_A()
    begin
        Cell('x e9 close tag', Bytes.Ascii('x') + 'E9' + Bytes.Ascii('</r>'));
        Cell('x e9 y', Bytes.Ascii('x') + 'E9' + Bytes.Ascii('y'));
        Cell('x e9 empty root', Bytes.Ascii('x') + 'E9' + Bytes.Ascii('<r/>'));
        Cell('x e9 lf', Bytes.Ascii('x') + 'E9' + '' + '0A' + '');
        Observer.Expect('x e9 close tag', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('x e9 close tag 2', 'same');
        Observer.Expect('x e9 close tag 3', 'same');
        Observer.Expect('x e9 y', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('x e9 y 2', 'same');
        Observer.Expect('x e9 y 3', 'same');
        Observer.Expect('x e9 empty root', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('x e9 empty root 2', 'same');
        Observer.Expect('x e9 empty root 3', 'same');
        Observer.Expect('x e9 lf', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('x e9 lf 2', 'same');
        Observer.Expect('x e9 lf 3', 'same');
        Observer.Verify();
    end;

    [Test]
    procedure E9_X_Tails_B()
    begin
        Cell('x e9 e9', Bytes.Ascii('x') + 'E9E9' + '');
        Cell('x e9 lt', Bytes.Ascii('x') + 'E9' + Bytes.Ascii('<'));
        Cell('xy e9', Bytes.Ascii('xy') + 'E9' + '');
        Cell('space x e9', Bytes.Ascii(' x') + 'E9' + '');
        Observer.Expect('x e9 e9', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('x e9 e9 2', 'same');
        Observer.Expect('x e9 e9 3', 'same');
        Observer.Expect('x e9 lt', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('x e9 lt 2', 'same');
        Observer.Expect('x e9 lt 3', 'same');
        Observer.Expect('xy e9', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('xy e9 2', 'same');
        Observer.Expect('xy e9 3', 'same');
        Observer.Expect('space x e9', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 2.'' at line 1 and position 2.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('space x e9 2', 'same');
        Observer.Expect('space x e9 3', 'same');
        Observer.Verify();
    end;

    [Test]
    procedure E9_XR_Tails_A()
    begin
        Cell('xr e9 last', Bytes.Ascii('x<r>') + 'E9' + '');
        Cell('xr e9 a close', Bytes.Ascii('x<r>') + 'E9' + Bytes.Ascii('a</r>'));
        Cell('xr e9 close y', Bytes.Ascii('x<r>') + 'E9' + Bytes.Ascii('</r>y'));
        Cell('xr e9 wrong close', Bytes.Ascii('x<r>') + 'E9' + Bytes.Ascii('</s>'));
        Observer.Expect('xr e9 last', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('xr e9 last 2', 'same');
        Observer.Expect('xr e9 last 3', 'same');
        Observer.Expect('xr e9 a close', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('xr e9 a close 2', 'same');
        Observer.Expect('xr e9 a close 3', 'same');
        Observer.Expect('xr e9 close y', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('xr e9 close y 2', 'same');
        Observer.Expect('xr e9 close y 3', 'same');
        Observer.Expect('xr e9 wrong close', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('xr e9 wrong close 2', 'same');
        Observer.Expect('xr e9 wrong close 3', 'same');
        Observer.Verify();
    end;

    [Test]
    procedure E9_XR_Tails_B()
    begin
        Cell('xr e9 e9 close', Bytes.Ascii('x<r>') + 'E9E9' + Bytes.Ascii('</r>'));
        Cell('xr e9 lf close', Bytes.Ascii('x<r>') + 'E9' + '' + '0A' + Bytes.Ascii('</r>'));
        Cell('xr text e9 close', Bytes.Ascii('x<r>a') + 'E9' + Bytes.Ascii('</r>'));
        Cell('xr e9 child', Bytes.Ascii('x<r>') + 'E9' + Bytes.Ascii('<b/></r>'));
        Observer.Expect('xr e9 e9 close', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('xr e9 e9 close 2', 'same');
        Observer.Expect('xr e9 e9 close 3', 'same');
        Observer.Expect('xr e9 lf close', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('xr e9 lf close 2', 'same');
        Observer.Expect('xr e9 lf close 3', 'same');
        Observer.Expect('xr text e9 close', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('xr text e9 close 2', 'same');
        Observer.Expect('xr text e9 close 3', 'same');
        Observer.Expect('xr e9 child', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('xr e9 child 2', 'same');
        Observer.Expect('xr e9 child 3', 'same');
        Observer.Verify();
    end;

    [Test]
    procedure Latin1Decl_Utf8Bytes_A()
    begin
        Cell('decl c3a9', Bytes.Ascii('<?xml version="1.0" encoding="iso-8859-1"?><r>') + 'C3A9' + Bytes.Ascii('</r>'));
        Cell('decl upper c3a9', Bytes.Ascii('<?xml version="1.0" encoding="ISO-8859-1"?><r>') + 'C3A9' + Bytes.Ascii('</r>'));
        Cell('decl c3a9 in attribute', Bytes.Ascii('<?xml version="1.0" encoding="iso-8859-1"?><r a="') + 'C3A9' + Bytes.Ascii('"/>'));
        Cell('decl euro', Bytes.Ascii('<?xml version="1.0" encoding="iso-8859-1"?><r>') + 'E282AC' + Bytes.Ascii('</r>'));
        Observer.Expect('decl c3a9', 'ok r=195,169 pos=1 eos=No');
        Observer.Expect('decl c3a9 2', 'same');
        Observer.Expect('decl c3a9 3', 'same');
        Observer.Expect('decl upper c3a9', 'ok r=195,169 pos=1 eos=No');
        Observer.Expect('decl upper c3a9 2', 'same');
        Observer.Expect('decl upper c3a9 3', 'same');
        Observer.Expect('decl c3a9 in attribute', 'ok r= a=195,169 pos=1 eos=No');
        Observer.Expect('decl c3a9 in attribute 2', 'same');
        Observer.Expect('decl c3a9 in attribute 3', 'same');
        Observer.Expect('decl euro', 'ok r=226,130,172 pos=1 eos=No');
        Observer.Expect('decl euro 2', 'same');
        Observer.Expect('decl euro 3', 'same');
        Observer.Verify();
    end;

    [Test]
    procedure Latin1Decl_Utf8Bytes_B()
    begin
        Cell('bom decl c3a9', 'EFBBBF' + Bytes.Ascii('<?xml version="1.0" encoding="iso-8859-1"?><r>') + 'C3A9' + Bytes.Ascii('</r>'));
        Cell('decl c3a9 e9', Bytes.Ascii('<?xml version="1.0" encoding="iso-8859-1"?><r>') + 'C3A9E9' + Bytes.Ascii('</r>'));
        Cell('decl lf c3a9', Bytes.Ascii('<?xml version="1.0" encoding="iso-8859-1"?>') + '0A' + Bytes.Ascii('<r>') + 'C3A9' + Bytes.Ascii('</r>'));
        Cell('decl single quotes c3a9', Bytes.Ascii('<?xml version=''1.0'' encoding=''iso-8859-1''?><r>') + 'C3A9' + Bytes.Ascii('</r>'));
        Observer.Expect('bom decl c3a9', 'ok r=195,169 pos=1 eos=No');
        Observer.Expect('bom decl c3a9 2', 'same');
        Observer.Expect('bom decl c3a9 3', 'same');
        Observer.Expect('decl c3a9 e9', 'ok r=195,169,233 pos=1 eos=No');
        Observer.Expect('decl c3a9 e9 2', 'same');
        Observer.Expect('decl c3a9 e9 3', 'same');
        Observer.Expect('decl lf c3a9', 'ok r=195,169 pos=1 eos=No');
        Observer.Expect('decl lf c3a9 2', 'same');
        Observer.Expect('decl lf c3a9 3', 'same');
        Observer.Expect('decl single quotes c3a9', 'ok r=195,169 pos=1 eos=No');
        Observer.Expect('decl single quotes c3a9 2', 'same');
        Observer.Expect('decl single quotes c3a9 3', 'same');
        Observer.Verify();
    end;
}
