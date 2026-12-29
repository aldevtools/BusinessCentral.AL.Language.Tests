// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-outstream-method
// Scope: in-scope
// Fixtures used: XmlWriteToPositionObjects.al; System Application codeunit "Temp Blob".
// Probe (al-runner issue 10603): where the next write into the Blob goes behind a WriteText or an XML document, for the writers
//   other than OutStream.Write (XMLport, Query.SaveAsXml and SaveAsCsv, Report.SaveAs, Media.ExportStream, and a few more in front
//   of them), and what an XML WriteTo does with the stored content of a Blob field that was read without CalcFields.
//   Measured on BC 28.5. A result is "<Blob length>:<bytes>": a printable character stands for itself, every other byte is ~XX.
//   The output of an XMLport as Xml, a query as Xml and a report as Xml is written [P], [Q], [R]. A result that ends in ... is a prefix.
//   Steps, separated by commas: T, W WriteText of 12, ABC; B Write(Integer); J JsonObject; C CopyStream; E XmlElement;
//   Dw, D8, D16, Dn an XmlDocument read with a windows-1252, utf-8, utf-16 or no declared encoding; X8, X1 a document built with a
//   utf-8 or iso-8859-1 declaration; P an XMLport as Xml; CSV, FIX a VariableText or FixedText XMLport with a text element; FCSV,
//   FFIX the same with a field element; Q, QC a query as Xml, Csv; R a report as Xml; M Media.ExportStream; O a second OutStream
//   on the Blob; O8 an OutStream with TextEncoding::UTF8.
// BC versions: 27, 28, 29

codeunit 96755 "XWP Writers Behind Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure PortBehindText_WritesNoByteOrderMark()
    // [SCENARIO] An XMLport as Xml behind a WriteText, a binary write, CopyStream or an XmlElement writes no byte order mark.
    begin
        Cell('T,P,P', '338:12[P][P]');
        Cell('T,O,P,P', '338:~FF~FE[P][P]');
        Cell('T,B,P', '174:12DCBA[P]');
        Cell('T,C,P', '176:12ABCDEF[P]');
        Cell('T,Dn,P', '170:12[P]');
        Cell('T,E,P', '170:12[P]');
    end;

    [Test]
    procedure PortBehindDocument_WritesNoByteOrderMark()
    // [SCENARIO] An XMLport as Xml behind an XML document writes no byte order mark.
    begin
        Cell('Dn,P', '170:~FF~FE[P]');
        Cell('D8,P', '211:' + Utf8() + '[P]');
        Cell('D8,P,P', '379:' + Utf8() + '[P][P]');
        Cell('X8,P', '225:' + BuiltUtf8() + '[P]');
        Cell('X8,P,P', '393:' + BuiltUtf8() + '[P][P]');
        Cell('X1,P', '227:' + BuiltIso() + '[P]');
        Cell('Dw,P,P', '383:' + W1252() + '[P][P]');
        Cell('Dw,O,P,P', '338:~FF~FE[P][P]');
        Cell('Dw,B,P', '219:' + W1252() + 'DCBA[P]');
        Cell('Dw,W,P', '218:' + W1252() + 'ABC[P]');
        Cell('Dw,J,P', '215:' + W1252() + '[P]');
    end;

    [Test]
    procedure QueryXmlBehindTextOrDocument_WritesNoByteOrderMark()
    // [SCENARIO] A query as Xml behind a WriteText or an XML document writes no byte order mark.
    begin
        Cell('T,P,Q', '1040:12[P][Q]');
        Cell('Dw,P,Q', '1085:' + W1252() + '[P][Q]');
        Cell('D8,Q', '913:' + Utf8() + '[Q]');
        Cell('X8,Q', '927:' + BuiltUtf8() + '[Q]');
        Cell('X1,Q', '929:' + BuiltIso() + '[Q]');
    end;

    [Test]
    procedure QueryXml_EmptyBlob_StreamStays()
    // [SCENARIO] Query.SaveAsXml leaves the stream where it was: the next export goes over its output.
    begin
        Cell('Q,Q', '873:~EF~BB~BF[Q]');
        Cell('Q,P', '873:~FF~FE[P]t-com:xml-msdata">...');
    end;

    [Test]
    procedure QueryXml_BehindTextOrDocument_StreamStays()
    // [SCENARIO] The same behind a WriteText or an XML document.
    begin
        Cell('T,Q,Q', '872:12[Q]');
        Cell('T,O,Q,Q', '873:~EF~BB~BF[Q]');
        Cell('T,Q,P', '872:12[P]-com:xml-msdata">...');
        Cell('Dw,Q,Q', '917:' + W1252() + '[Q]');
        Cell('Dw,Q,W', '917:' + W1252() + 'ABC...');
    end;

    [Test]
    procedure ReportXml_EmptyBlob_StreamStays()
    // [SCENARIO] Report.SaveAs as Xml leaves the stream where it was: a second report goes over the first.
    begin
        Bytes('R,R', '~EF~BB~BF[R]');
    end;

    [Test]
    procedure ReportXml_BehindTextOrDocument_StreamStays()
    // [SCENARIO] The next write after a report as Xml goes over the report.
    begin
        Bytes('T,R,W', '12ABC[R]');
        Bytes('Dw,R,W', W1252() + 'ABC[R]');
        Bytes('D8,R,W', Utf8() + 'ABC[R]');
        Bytes('D16,R,W', Utf16() + 'ABC[R]');
        Bytes('X8,R,W', BuiltUtf8() + 'ABC[R]');
        Bytes('Dw,R,P', W1252() + '[P]...');
    end;

    [Test]
    procedure ReportXml_BlobLength()
    // [SCENARIO] The Blob length behind a report as Xml. The length holds the report's own output.
    begin
        Cell('T,R,W', '1714:12ABC[R]');
        Cell('R,R', '1712:~EF~BB~BF[R]');
        Cell('Dw,R,W', '1759:' + W1252() + 'ABC[R]');
        Cell('D8,R,W', '1755:' + Utf8() + 'ABC[R]');
        Cell('D16,R,W', '1796:' + Utf16() + 'ABC[R]');
        Cell('X8,R,W', '1769:' + BuiltUtf8() + 'ABC[R]');
        Cell('Dw,R,P', '1759:' + W1252() + '[P]...');
    end;

    [Test]
    procedure MediaExportStream_StreamStays()
    // [SCENARIO] Media.ExportStream leaves the stream where it was.
    begin
        Cell('T,M,W', '7:12ABCIA');
        Cell('Dw,M,W', '52:' + W1252() + 'ABCIA');
        Cell('D8,M,W', '48:' + Utf8() + 'ABCIA');
        Cell('D16,M,W', '94:' + Utf16() + 'ABCIA~00/~00>~00');
        Cell('X8,M,W', '62:' + BuiltUtf8() + 'ABCIA');
        Cell('Dw,M,P', '215:' + W1252() + '[P]');
    end;

    [Test]
    procedure QueryCsv_StreamStays()
    // [SCENARIO] Query.SaveAsCsv behind a WriteText or an XML document, then a WriteText.
    begin
        Cell('T,QC,W', '15:12ABCTxt~0D~0A5,q~0D~0A');
        Cell('Dw,QC,W', '60:' + W1252() + 'ABCTxt~0D~0A5,q~0D~0A');
        Cell('D8,QC,W', '56:' + Utf8() + 'ABCTxt~0D~0A5,q~0D~0A');
    end;

    [Test]
    procedure XmlPort_StreamGoesBehind()
    // [SCENARIO] The next write after an XMLport as Xml goes behind its output.
    begin
        Cell('Dw,P,W', '218:' + W1252() + '[P]ABC');
    end;

    [Test]
    procedure CsvPortFieldElement_StreamGoesBehind()
    // [SCENARIO] The same for a VariableText XMLport with a field element.
    begin
        Cell('T,FCSV,W', '10:12"val"ABC');
        Cell('Dw,FCSV,W', '55:' + W1252() + '"val"ABC');
        Cell('D8,FCSV,W', '51:' + Utf8() + '"val"ABC');
    end;

    [Test]
    procedure FixedPortFieldElement_StreamGoesBehind()
    // [SCENARIO] The same for a FixedText XMLport with a field element.
    begin
        Cell('T,FFIX,W', '10:12val  ABC');
        Cell('Dw,FFIX,W', '55:' + W1252() + 'val  ABC');
        Cell('D8,FFIX,W', '51:' + Utf8() + 'val  ABC');
    end;

    [Test]
    procedure CsvPortTextElement_StreamGoesBehind()
    // [SCENARIO] The same for a VariableText XMLport with a text element.
    begin
        Cell('T,CSV,W', '10:12"csv"ABC');
        Cell('Dw,CSV,W', '55:' + W1252() + '"csv"ABC');
        Cell('D8,CSV,W', '51:' + Utf8() + '"csv"ABC');
    end;

    [Test]
    procedure FixedPortTextElement_StreamGoesBehind()
    // [SCENARIO] The same for a FixedText XMLport with a text element.
    begin
        Cell('T,FIX,W', '10:12fix  ABC');
        Cell('Dw,FIX,W', '55:' + W1252() + 'fix  ABC');
        Cell('D8,FIX,W', '51:' + Utf8() + 'fix  ABC');
    end;

    [Test]
    procedure ExportBehindExport_EmptyBlob_NoByteOrderMarkBehindTheStart()
    // [SCENARIO] A second export behind an XMLport in a Blob without text or XML writes no byte order mark.
    begin
        Cell('P,P', '338:~FF~FE[P][P]');
        Cell('P,Q', '1040:~FF~FE[P][Q]');
    end;

    [Test]
    procedure ExportBehindBinaryWrite_WritesNoByteOrderMark()
    // [SCENARIO] An export behind Write(Integer) writes no byte order mark.
    begin
        Cell('B,P', '172:DCBA[P]');
        Cell('B,Q', '874:DCBA[Q]');
    end;

    [Test]
    procedure ExportBehindCopyStream_WritesNoByteOrderMark()
    // [SCENARIO] An export behind CopyStream writes no byte order mark.
    begin
        Cell('C,P', '174:ABCDEF[P]');
    end;

    [Test]
    procedure ExportBehindUtf8Text_WritesNoByteOrderMark()
    // [SCENARIO] An export behind a WriteText of a utf-8 OutStream writes no byte order mark.
    begin
        Cell('O8,T,P', '170:12[P]');
        Cell('O8,T,Q', '872:12[Q]');
    end;

    [Test]
    procedure StoredContentWithoutCalcFields_IsNotWrittenOver()
    // [SCENARIO] A database record read without CalcFields: its stored content never gets into the document that is written.
    begin
        Stored(200, 'D8', '48:' + Utf8() + '<r />');
        Stored(20, 'D8', '48:' + Utf8() + '<r />');
        Stored(200, 'Dw', '52:' + W1252() + '<r />');
        Stored(20, 'Dw', '52:' + W1252() + '<r />');
        Stored(200, 'Dw,W', '52:' + W1252() + 'ABC/>');
        Stored(200, 'X8', '62:' + BuiltUtf8() + '<r />');
        Stored(200, 'X1', '64:' + BuiltIso() + '<r />');
        Stored(200, 'Dn', '48:' + Utf8() + '<r />');
    end;

    [Test]
    procedure TemporaryStoredContent_ShorterThanTheDocument()
    // [SCENARIO] The same for a temporary record whose stored content is shorter than the document.
    begin
        StoredTemp(20, 'D8', '48:' + Utf8() + '<r />');
        StoredTemp(20, 'Dw', '52:' + W1252() + '<r />');
    end;

    [Test]
    procedure TemporaryStoredContent_LongerThanTheDocument_IsReplaced()
    // [SCENARIO] A temporary record whose stored content is longer than the document: the document alone is stored.
    begin
        StoredTemp(200, 'D8', '48:' + Utf8() + '<r />');
        StoredTemp(200, 'Dw', '52:' + W1252() + '<r />');
        StoredTemp(200, 'X8', '62:' + BuiltUtf8() + '<r />');
        StoredTemp(200, 'Dn', '48:' + Utf8() + '<r />');
    end;

    [Test]
    procedure TemporaryStoredContent_LongerThanTheText_IsReplaced()
    // [SCENARIO] The same for a WriteText.
    begin
        StoredTemp(200, 'W', '3:ABC');
    end;

    [Test]
    procedure BuiltDocument_CharacterWithoutAByte_IsWrittenAsReference()
    // [SCENARIO] A built document writes a character its declared encoding has no byte for as a character reference.
    var
        Umlaut: Text[1];
        Euro: Text[1];
    begin
        Umlaut[1] := 228;
        Euro[1] := 8364;
        Built('iso-8859-1', Euro, '74:' + BuiltIso() + '<r>&#x20AC;</r>');
        Built('ISO-8859-1', Umlaut + Euro, '75:<?xml version="1.0" encoding="ISO-8859-1" standalone=""?>~0D~0A<r>~E4&#x20AC;</r>');
        Built('latin1', Umlaut + Euro, '71:<?xml version="1.0" encoding="latin1" standalone=""?>~0D~0A<r>~E4&#x20AC;</r>');
        Built('us-ascii', Umlaut + Euro, '78:<?xml version="1.0" encoding="us-ascii" standalone=""?>~0D~0A<r>&#xE4;&#x20AC;</r>');
    end;

    local procedure Built(Encoding: Text; Value: Text; Expected: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Doc: XmlDocument;
        OutS: OutStream;
        InS: InStream;
    begin
        Doc := XmlDocument.Create();
        Doc.SetDeclaration(XmlDeclaration.Create('1.0', Encoding, ''));
        Doc.Add(XmlElement.Create('r', '', Value));
        TempBlob.CreateOutStream(OutS);
        Doc.WriteTo(OutS);
        TempBlob.CreateInStream(InS);
        Same(Encoding, Expected, Format(TempBlob.Length()) + ':' + Dump(InS));
    end;

    local procedure W1252(): Text
    begin
        exit('<?xml version="1.0" encoding="windows-1252"?>~0D~0A');
    end;

    local procedure Utf8(): Text
    begin
        exit('~EF~BB~BF<?xml version="1.0" encoding="utf-8"?>~0D~0A');
    end;

    local procedure BuiltUtf8(): Text
    begin
        exit('~EF~BB~BF<?xml version="1.0" encoding="utf-8" standalone=""?>~0D~0A');
    end;

    local procedure BuiltIso(): Text
    begin
        exit('<?xml version="1.0" encoding="iso-8859-1" standalone=""?>~0D~0A');
    end;

    local procedure Utf16() Result: Text
    var
        Declaration: Text;
        I: Integer;
    begin
        Declaration := '<?xml version="1.0" encoding="utf-16"?>';
        Result := '~FF~FE';
        for I := 1 to StrLen(Declaration) do
            Result += CopyStr(Declaration, I, 1) + '~00';
        exit(Result + '~0D~00~0A~00');
    end;

    local procedure WriteDoc(Step: Text; var Target: OutStream)
    var
        Doc: XmlDocument;
        Element: XmlElement;
    begin
        case Step of
            'Dw':
                XmlDocument.ReadFrom('<?xml version="1.0" encoding="windows-1252"?><r/>', Doc);
            'D8':
                XmlDocument.ReadFrom('<?xml version="1.0" encoding="utf-8"?><r/>', Doc);
            'D16':
                XmlDocument.ReadFrom('<?xml version="1.0" encoding="utf-16"?><r/>', Doc);
            'Dn':
                XmlDocument.ReadFrom('<r/>', Doc);
            'X8', 'X1':
                begin
                    Doc := XmlDocument.Create();
                    if Step = 'X8' then
                        Doc.SetDeclaration(XmlDeclaration.Create('1.0', 'utf-8', ''))
                    else
                        Doc.SetDeclaration(XmlDeclaration.Create('1.0', 'iso-8859-1', ''));
                    Doc.Add(XmlElement.Create('r'));
                end;
            'E':
                begin
                    Element := XmlElement.Create('r');
                    Element.WriteTo(Target);
                    exit;
                end;
        end;
        Doc.WriteTo(Target);
    end;

    local procedure Write(Step: Text; var Target: OutStream)
    var
        Rec: Record "XWP Rec";
        Source: Codeunit "Temp Blob";
        SourceOut: OutStream;
        SourceIn: InStream;
        Q: Query "XWP Query";
        J: JsonObject;
    begin
        case Step of
            'T':
                Target.WriteText('12');
            'W':
                Target.WriteText('ABC');
            'B':
                Target.Write(1094861636);
            'J':
                begin
                    J.Add('k', 7);
                    J.WriteTo(Target);
                end;
            'C':
                begin
                    Source.CreateOutStream(SourceOut);
                    SourceOut.WriteText('ABCDEF');
                    Source.CreateInStream(SourceIn);
                    CopyStream(Target, SourceIn);
                end;
            'P':
                Xmlport.Export(Xmlport::"XWP Port", Target);
            'CSV':
                Xmlport.Export(Xmlport::"XWP Behind Csv Port", Target);
            'FIX':
                Xmlport.Export(Xmlport::"XWP Behind Fixed Port", Target);
            'FCSV', 'FFIX':
                begin
                    Rec.DeleteAll();
                    Rec.PK := 1;
                    Rec.Txt := 'val';
                    Rec.Insert();
                    if Step = 'FCSV' then
                        Xmlport.Export(Xmlport::"XWP Behind Csv Field Port", Target)
                    else
                        Xmlport.Export(Xmlport::"XWP Behind Fixed Field Port", Target);
                end;
            'Q', 'QC':
                begin
                    Rec.DeleteAll();
                    Rec.PK := 5;
                    Rec.Txt := 'q';
                    Rec.Insert();
                    if Step = 'Q' then
                        Q.SaveAsXml(Target)
                    else
                        Q.SaveAsCsv(Target);
                end;
            'R':
                Report.SaveAs(Report::"XWDE Last Report", '', ReportFormat::Xml, Target);
            'M':
                begin
                    Source.CreateOutStream(SourceOut);
                    SourceOut.WriteText('MEDIA');
                    Source.CreateInStream(SourceIn);
                    Rec.Pic.ImportStream(SourceIn, 'm', 'text/plain');
                    Rec.Pic.ExportStream(Target);
                end;
            else
                WriteDoc(Step, Target);
        end;
    end;

    // The bytes the writer Step leaves in an empty Blob, without a byte order mark.
    local procedure Alone(Step: Text) Result: Text
    var
        Own: Codeunit "Temp Blob";
        OwnOut: OutStream;
        InS: InStream;
    begin
        Own.CreateOutStream(OwnOut);
        Write(Step, OwnOut);
        Own.CreateInStream(InS);
        Result := Dump(InS);
        exit(Result.Replace('~FF~FE', '').Replace('~EF~BB~BF', ''));
    end;

    local procedure Dump(var InS: InStream) Result: Text
    var
        B: Byte;
        C: Char;
    begin
        while not InS.EOS() do begin
            InS.Read(B);
            C := B;
            if (B >= 32) and (B < 126) then
                Result += Format(C)
            else
                Result += '~' + CopyStr('0123456789ABCDEF', B div 16 + 1, 1) + CopyStr('0123456789ABCDEF', B mod 16 + 1, 1);
        end;
    end;

    // The Blob length and the bytes behind the steps.
    local procedure Cell(Steps: Text; Expected: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Actual: Text;
    begin
        Actual := Run(Steps, TempBlob);
        Same(Steps, Expected, Format(TempBlob.Length()) + ':' + Actual);
    end;

    // The bytes only.
    local procedure Bytes(Steps: Text; Expected: Text)
    var
        TempBlob: Codeunit "Temp Blob";
    begin
        Same(Steps, Expected, Run(Steps, TempBlob));
    end;

    local procedure Run(Steps: Text; var TempBlob: Codeunit "Temp Blob") Actual: Text
    var
        OutS: OutStream;
        InS: InStream;
        Step: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        foreach Step in Steps.Split(',') do
            case Step of
                'O':
                    TempBlob.CreateOutStream(OutS);
                'O8':
                    TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
                else
                    Write(Step, OutS);
            end;
        TempBlob.CreateInStream(InS);
        Actual := Dump(InS);
        foreach Step in Steps.Split(',') do
            if Step in ['P', 'Q', 'R'] then
                Actual := Actual.Replace(Alone(Step), '[' + Step + ']');
    end;

    local procedure Stored(Length: Integer; Steps: Text; Expected: Text)
    var
        Rec: Record "XWP Rec";
    begin
        StoredIn(Rec, Length, Steps, Expected);
    end;

    local procedure StoredTemp(Length: Integer; Steps: Text; Expected: Text)
    var
        TempRec: Record "XWP Rec" temporary;
    begin
        StoredIn(TempRec, Length, Steps, Expected);
    end;

    // Data holds Length bytes 'o'; the record is read without CalcFields, written and modified.
    local procedure StoredIn(var Rec: Record "XWP Rec"; Length: Integer; Steps: Text; Expected: Text)
    var
        RecOut: OutStream;
        InS: InStream;
        Step: Text;
    begin
        Rec.DeleteAll();
        Rec.Init();
        Rec.PK := 1;
        Rec.Data.CreateOutStream(RecOut);
        RecOut.WriteText(PadStr('', Length, 'o'));
        Rec.Insert();
        Clear(Rec);
        Rec.Get(1);
        Rec.Data.CreateOutStream(RecOut);
        foreach Step in Steps.Split(',') do
            Write(Step, RecOut);
        Rec.Modify();
        Clear(Rec);
        Rec.Get(1);
        Rec.CalcFields(Data);
        Rec.Data.CreateInStream(InS);
        Same(Steps, Expected, Format(Rec.Data.Length()) + ':' + Dump(InS));
    end;

    local procedure Same(Steps: Text; Expected: Text; Actual: Text)
    begin
        if Expected.EndsWith('...') then
            if Actual.StartsWith(Expected.TrimEnd('.')) then
                exit;
        Assert.AreEqual(Expected, Actual, 'BC 28.5 wrote these bytes for ' + Steps);
    end;
}

xmlport 96755 "XWP Behind Csv Port"
{
    Direction = Export;
    Format = VariableText;

    schema
    {
        textelement(port)
        {
            tableelement(Line; Integer)
            {
                SourceTableView = where(Number = const(1));

                textelement(v)
                {
                    trigger OnBeforePassVariable()
                    begin
                        v := 'csv';
                    end;
                }
            }
        }
    }
}

xmlport 96756 "XWP Behind Fixed Port"
{
    Direction = Export;
    Format = FixedText;

    schema
    {
        textelement(port)
        {
            tableelement(Line; Integer)
            {
                SourceTableView = where(Number = const(1));

                textelement(v)
                {
                    Width = 5;

                    trigger OnBeforePassVariable()
                    begin
                        v := 'fix';
                    end;
                }
            }
        }
    }
}

xmlport 96757 "XWP Behind Csv Field Port"
{
    Direction = Export;
    Format = VariableText;

    schema
    {
        textelement(port)
        {
            tableelement(Rec; "XWP Rec")
            {
                fieldelement(Txt; Rec.Txt) { }
            }
        }
    }
}

xmlport 96758 "XWP Behind Fixed Field Port"
{
    Direction = Export;
    Format = FixedText;

    schema
    {
        textelement(port)
        {
            tableelement(Rec; "XWP Rec")
            {
                fieldelement(Txt; Rec.Txt) { Width = 5; }
            }
        }
    }
}

// The name is part of the report's Xml output, so of the lengths in ReportXml_BlobLength.
report 96755 "XWDE Last Report"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Line; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }
        }
    }
}
