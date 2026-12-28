// Fixtures of the XML WriteTo position tests (XmlWriteToStreamPosition.al, XmlWriteToOverOldBytes.al, XmlWriteToPositionForms.al,
// XmlWriteToWritersBehind.al and al-language-onprem/datatypes/file/data-type/XmlWriteToFilePosition.al).
//
// Every result is a text "first=<length after the first WriteTo> blob=<length at the end>:<bytes>". The bytes are exact: a printable
// ASCII byte stands for itself, CR is \r, LF is \n, and every other byte (also \ { } and the apostrophe) is its hex value in braces.
//
// Form of a document (procedure Doc): P parsed with a declared encoding, L the same with a line feed behind the declaration,
// PY / PO parsed with standalone yes / no, PN / LN a declaration without encoding (LN with the line feed), C / CA a comment before /
// after the root, I a processing instruction, T a document type, K a root with content, NC a comment and no declaration, N no
// declaration, X / XY built with XmlDeclaration.Create (standalone empty / yes), E an XmlElement.
// A prefix in front of the form (procedure WriteDoc): n through an XmlNode, d XmlWriteOptions never set, o PreserveWhitespace(false),
// p PreserveWhitespace(true), t PreserveWhitespace(true) and then (false).
table 96749 "XWP Rec"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(2; Data; Blob) { }
        field(3; Txt; Text[20]) { }
        field(4; Pic; Media) { }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

query 96752 "XWP Query"
{
    QueryType = Normal;

    elements
    {
        dataitem(Rec; "XWP Rec")
        {
            column(PK; PK) { }
            column(Txt; Txt) { }
        }
    }
}

xmlport 96750 "XWP Port"
{
    Direction = Export;
    Format = Xml;

    schema
    {
        textelement(port)
        {
            textelement(v)
            {
                trigger OnBeforePassVariable()
                begin
                    v := 'q';
                end;
            }
        }
    }
}

xmlport 96751 "XWP Port Text"
{
    Direction = Export;
    Format = VariableText;

    schema
    {
        textelement(port)
        {
            tableelement(Int; Integer)
            {
                SourceTableView = where(Number = const(1));

                textelement(v)
                {
                    trigger OnBeforePassVariable()
                    begin
                        v := 'q';
                    end;
                }
            }
        }
    }
}

codeunit 96754 "XWP Cells"
{
    var
        TempBlob: Codeunit "Temp Blob";
        Other: Codeunit "Temp Blob";

    procedure Doc(Form: Text; Enc: Text; Root: Text) Result: XmlDocument
    var
        LF: Text;
        Xml: Text;
    begin
        LF := ' ';
        LF[1] := 10;
        case Form of
            'P':
                Xml := '<?xml version="1.0" encoding="' + Enc + '"?><' + Root + '/>';
            'L':
                Xml := '<?xml version="1.0" encoding="' + Enc + '"?>' + LF + '<' + Root + '/>';
            'PY':
                Xml := '<?xml version="1.0" encoding="' + Enc + '" standalone="yes"?><' + Root + '/>';
            'PN':
                Xml := '<?xml version="1.0"?><' + Root + '/>';
            'LN':
                Xml := '<?xml version="1.0"?>' + LF + '<' + Root + '/>';
            'PO':
                Xml := '<?xml version="1.0" encoding="' + Enc + '" standalone="no"?><' + Root + '/>';
            'C':
                Xml := '<?xml version="1.0" encoding="' + Enc + '"?><!--c--><' + Root + '/>';
            'CA':
                Xml := '<?xml version="1.0" encoding="' + Enc + '"?><' + Root + '/><!--c-->';
            'I':
                Xml := '<?xml version="1.0" encoding="' + Enc + '"?><?p q?><' + Root + '/>';
            'T':
                Xml := '<?xml version="1.0" encoding="' + Enc + '"?><!DOCTYPE ' + Root + '><' + Root + '/>';
            'K':
                Xml := '<?xml version="1.0" encoding="' + Enc + '"?><' + Root + ' a="1"><b>t</b><c/></' + Root + '>';
            'NC':
                Xml := '<!--c--><' + Root + '/>';
            'N':
                Xml := '<' + Root + '/>';
            'X', 'XY':
                begin
                    Result := XmlDocument.Create();
                    if Form = 'X' then
                        Result.SetDeclaration(XmlDeclaration.Create('1.0', Enc, ''))
                    else
                        Result.SetDeclaration(XmlDeclaration.Create('1.0', Enc, 'yes'));
                    Result.Add(XmlElement.Create(Root));
                    exit;
                end;
        end;
        XmlDocument.ReadFrom(Xml, Result);
    end;

    procedure WriteDoc(Form: Text; Enc: Text; Root: Text; var OutS: OutStream)
    var
        D: XmlDocument;
        El: XmlElement;
        N: XmlNode;
        Opt: XmlWriteOptions;
        Via: Text;
    begin
        if Form[1] in ['n', 'o', 'p', 'd', 't'] then begin
            Via := CopyStr(Form, 1, 1);
            Form := CopyStr(Form, 2);
        end;
        case Via of
            'o':
                Opt.PreserveWhitespace(false);
            'p':
                Opt.PreserveWhitespace(true);
            't':
                begin
                    Opt.PreserveWhitespace(true);
                    Opt.PreserveWhitespace(false);
                end;
        end;
        if Form = 'E' then begin
            El := XmlElement.Create(Root);
            case Via of
                '':
                    El.WriteTo(OutS);
                'n':
                    begin
                        N := El.AsXmlNode();
                        N.WriteTo(OutS);
                    end;
                else
                    El.WriteTo(Opt, OutS);
            end;
            exit;
        end;
        D := Doc(Form, Enc, Root);
        case Via of
            '':
                D.WriteTo(OutS);
            'n':
                begin
                    N := D.AsXmlNode();
                    N.WriteTo(OutS);
                end;
            else
                D.WriteTo(Opt, OutS);
        end;
    end;

    // The second write through the same OutStream.
    procedure Next(How: Text; var OutS: OutStream)
    var
        Rec: Record "XWP Rec";
        El: XmlElement;
        J: JsonObject;
        Q: Query "XWP Query";
        InS: InStream;
        OtherOut: OutStream;
    begin
        case How of
            '':
                ;
            'W':
                OutS.WriteText('ABC');
            'WW':
                begin
                    OutS.WriteText('ABC');
                    OutS.WriteText('DEF');
                end;
            'BIN':
                OutS.Write(1094861636);
            'EL':
                begin
                    El := XmlElement.Create('zz');
                    El.WriteTo(OutS);
                end;
            'JSON':
                begin
                    J.Add('k', 7);
                    J.WriteTo(OutS);
                end;
            'PORT':
                Xmlport.Export(Xmlport::"XWP Port", OutS);
            'PORTTXT':
                Xmlport.Export(Xmlport::"XWP Port Text", OutS);
            'QXML', 'QCSV':
                begin
                    Rec.DeleteAll();
                    Rec.Init();
                    Rec.PK := 5;
                    Rec.Txt := 'q';
                    Rec.Insert();
                    if How = 'QXML' then
                        Q.SaveAsXml(OutS)
                    else
                        Q.SaveAsCsv(OutS, 0, ',');
                end;
            'COPY':
                begin
                    Clear(Other);
                    Other.CreateOutStream(OtherOut);
                    OtherOut.WriteText('ABCDEF');
                    Other.CreateInStream(InS);
                    CopyStream(OutS, InS);
                end;
        end;
    end;

    // A document (none when Form is empty), then How, into an empty Temp Blob.
    procedure Cell(Form: Text; Enc: Text; How: Text): Text
    begin
        exit(CellFrom('', TextEncoding::MSDos, Form, Enc, How));
    end;

    procedure CellFrom(Before: Text; StreamEnc: TextEncoding; Form: Text; Enc: Text; How: Text): Text
    var
        OutS: OutStream;
        L1: Integer;
    begin
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS, StreamEnc);
        if Before <> '' then
            OutS.WriteText(Before);
        if Form <> '' then
            WriteDoc(Form, Enc, 'r', OutS);
        L1 := TempBlob.Length();
        Next(How, OutS);
        exit(Report(L1));
    end;

    // Two documents through one OutStream into an empty Temp Blob; the second root is named second.
    procedure CellDoc(Form: Text; Enc: Text; Form2: Text; Enc2: Text; How: Text): Text
    begin
        exit(Two(0, Form, Enc, 'r', Form2, Enc2, How));
    end;

    // A second OutStream on the same Blob, opened before or after the document, writes ABC; then the first one writes xyz.
    procedure CellTwoStreams(OpenLate: Boolean; Form: Text; Enc: Text): Text
    var
        OutS: OutStream;
        OutS2: OutStream;
        L1: Integer;
    begin
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        if not OpenLate then
            TempBlob.CreateOutStream(OutS2);
        WriteDoc(Form, Enc, 'r', OutS);
        L1 := TempBlob.Length();
        if OpenLate then
            TempBlob.CreateOutStream(OutS2);
        OutS2.WriteText('ABC');
        OutS.WriteText('xyz');
        exit(Report(L1));
    end;

    // The record's Blob field is assigned from another record between the first and the second write.
    procedure CellReplaced(Form: Text; Enc: Text; OtherText: Text; How: Text): Text
    var
        A: Record "XWP Rec";
        B: Record "XWP Rec";
        OutS: OutStream;
        OtherOut: OutStream;
        InS: InStream;
        Result: Text;
        L1: Integer;
    begin
        B.Data.CreateOutStream(OtherOut);
        OtherOut.WriteText(OtherText);
        A.Data.CreateOutStream(OutS);
        if Form = '' then
            OutS.WriteText('12')
        else
            WriteDoc(Form, Enc, 'r', OutS);
        L1 := A.Data.Length();
        A.Data := B.Data;
        Next(How, OutS);
        A.Data.CreateInStream(InS);
        Result := Format(A.Data.Length()) + ':' + Show(InS);
        B.Data.CreateInStream(InS);
        exit(StrSubstNo('first=%1 a=%2 other=%3:%4', L1, Result, B.Data.Length(), Show(InS)));
    end;

    // The Blob holds Length old bytes (abcdefghij repeated); a new OutStream writes Before, the document, then How.
    procedure Over(Length: Integer; Before: Text; Form: Text; Enc: Text; How: Text): Text
    begin
        exit(OverRoot(Length, Before, Form, Enc, 'r', How));
    end;

    procedure OverRoot(Length: Integer; Before: Text; Form: Text; Enc: Text; Root: Text; How: Text): Text
    var
        First: OutStream;
        OutS: OutStream;
        L1: Integer;
    begin
        Clear(TempBlob);
        if Length > 0 then begin
            TempBlob.CreateOutStream(First);
            First.WriteText(Old(Length));
        end;
        TempBlob.CreateOutStream(OutS);
        if Before <> '' then
            OutS.WriteText(Before);
        WriteDoc(Form, Enc, Root, OutS);
        L1 := TempBlob.Length();
        Next(How, OutS);
        exit(Report(L1));
    end;

    // Both OutStreams are opened first; the old bytes come through the other one.
    procedure OverOpenBefore(Length: Integer; Form: Text; Enc: Text; How: Text): Text
    var
        First: OutStream;
        OutS: OutStream;
        L1: Integer;
    begin
        Clear(TempBlob);
        TempBlob.CreateOutStream(First);
        TempBlob.CreateOutStream(OutS);
        First.WriteText(Old(Length));
        WriteDoc(Form, Enc, 'r', OutS);
        L1 := TempBlob.Length();
        Next(How, OutS);
        exit(Report(L1));
    end;

    // Two documents through one OutStream, over Length old bytes.
    procedure Two(Length: Integer; Form: Text; Enc: Text; Root: Text; Form2: Text; Enc2: Text; How: Text): Text
    var
        First: OutStream;
        OutS: OutStream;
        L1: Integer;
    begin
        Clear(TempBlob);
        if Length > 0 then begin
            TempBlob.CreateOutStream(First);
            First.WriteText(Old(Length));
        end;
        TempBlob.CreateOutStream(OutS);
        WriteDoc(Form, Enc, Root, OutS);
        L1 := TempBlob.Length();
        WriteDoc(Form2, Enc2, 'second', OutS);
        Next(How, OutS);
        exit(Report(L1));
    end;

    local procedure Report(L1: Integer): Text
    var
        InS: InStream;
    begin
        TempBlob.CreateInStream(InS);
        exit(StrSubstNo('first=%1 blob=%2:%3', L1, TempBlob.Length(), Show(InS)));
    end;

    procedure Show(var InS: InStream) Result: Text
    var
        Digits: Text;
        B: Byte;
        C: Char;
    begin
        Digits := '0123456789ABCDEF';
        while not InS.EOS() do begin
            InS.Read(B);
            case true of
                B = 13:
                    Result += '\r';
                B = 10:
                    Result += '\n';
                (B < 32) or (B > 126) or (B = 92) or (B = 123) or (B = 125) or (B = 39):
                    Result += '{' + CopyStr(Digits, B div 16 + 1, 1) + CopyStr(Digits, B mod 16 + 1, 1) + '}';
                else begin
                    C := B;
                    Result += Format(C);
                end;
            end;
        end;
    end;

    // The first Length characters of abcdefghij repeated.
    procedure Old(Length: Integer) Result: Text
    begin
        while StrLen(Result) < Length do
            Result += 'abcdefghij';
        exit(CopyStr(Result, 1, Length));
    end;

    // Value as UTF-16 little endian bytes in the notation of Show. A | stands for CR LF.
    procedure W16(Value: Text): Text
    begin
        exit(Wide(Value, '{00}'));
    end;

    // Value as UTF-32 little endian bytes in the notation of Show. A | stands for CR LF.
    procedure W32(Value: Text): Text
    begin
        exit(Wide(Value, '{00}{00}{00}'));
    end;

    local procedure Wide(Value: Text; Zeros: Text) Result: Text
    var
        I: Integer;
    begin
        for I := 1 to StrLen(Value) do
            if CopyStr(Value, I, 1) = '|' then
                Result += '\r' + Zeros + '\n' + Zeros
            else
                Result += CopyStr(Value, I, 1) + Zeros;
    end;

    // The bytes Query.SaveAsXml writes for the one row of "XWP Query".
    procedure QueryXml(): Text
    var
        Xml: TextBuilder;
    begin
        Xml.Append('<?xml version="1.0" standalone="yes"?>\r\n<DataSet>\r\n');
        Xml.Append('  <xs:schema id="NewDataSet" xmlns="" xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:msdata="urn:schemas-microsoft-com:xml-msdata">\r\n');
        Xml.Append('    <xs:element name="NewDataSet" msdata:IsDataSet="true" msdata:MainDataTable="Result" msdata:Locale="">\r\n');
        Xml.Append('      <xs:complexType>\r\n        <xs:choice minOccurs="0" maxOccurs="unbounded">\r\n');
        Xml.Append('          <xs:element name="Result" msdata:Locale="">\r\n            <xs:complexType>\r\n              <xs:sequence>\r\n');
        Xml.Append('                <xs:element name="PK" type="xs:int" minOccurs="0" />\r\n');
        Xml.Append('                <xs:element name="Txt" type="xs:string" minOccurs="0" />\r\n');
        Xml.Append('              </xs:sequence>\r\n            </xs:complexType>\r\n          </xs:element>\r\n');
        Xml.Append('        </xs:choice>\r\n      </xs:complexType>\r\n    </xs:element>\r\n  </xs:schema>\r\n');
        Xml.Append('  <Result>\r\n    <PK>5</PK>\r\n    <Txt>q</Txt>\r\n  </Result>\r\n</DataSet>');
        exit(Xml.ToText());
    end;
}
