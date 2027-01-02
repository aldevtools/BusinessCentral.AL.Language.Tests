// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-outstream-method
// Scope: in-scope
// Probe (al-runner issue 10603): two writers into one OutStream, then WriteText('ZZ'), which shows where the stream stands.
//   Every writer of the list below is the first and the second writer, on a Temp Blob (the XmlWriteMatrix*Writers tests) and on a
//   File (XmlWriteMatrixFile.al, on-premises app). The rules, as BC 28.5 showed them on exact bytes:
//   1. A stream has one position (two OutStreams of one File have one each, XmlWriteMatrixFile.al). A writer writes there and
//      overwrites; the content grows only past the end. Nothing is cut off.
//   2. A byte order mark is written only at position 0. A report as Xml writes its mark at every position.
//   3. Behind the write the position is: behind the bytes written (W, B, At); the end of the content (P, CSV, FIX); where it was
//      before the write (E, Co, Tx, Cd, Pi, Q, QC, R, M).
//   4. An XmlDocument (D8, Dw, D16, Do) puts its mark and declaration at the position and its root at the END of the content.
//      The position is left in front of the root.
//   5. A File gives the same bytes as a Blob, except behind SaveAsCsv (6).
//   6. SaveAsCsv closes a File stream: the next write fails. A report or Media.ExportStream as that next write ends in a CLR
//      exception that asserterror cannot catch, so those two are asserted on a Blob only.
//   A cell is asserted as: the stored bytes equal the two writers' own outputs, each taken alone from an empty Blob, put
//   together by these rules (procedure Expected). A report changes a few bytes from one export to the next: a cell with a report
//   compares the length within 4 bytes, the first 60 and the last 16 bytes.
//   A node through XmlNode (prefix n), with XmlWriteOptions (o) or both (x) follows rule 3 like its own type; behind every first
//   writer, as SaveAsCsv behind every pair of writers, a chain is asserted the same way. Those chains were measured on a Temp
//   Blob and on a File.
// Writers: W WriteText('AB'), B Write(Integer); D8, Dw, D16 an XmlDocument read with a utf-8, windows-1252 or utf-16
//   declaration, Do the utf-8 one with XmlWriteOptions.PreserveWhitespace; E XmlElement, Co XmlComment, Tx XmlText, Cd XmlCData,
//   Pi XmlProcessingInstruction, At XmlAttribute; Q, QC Query.SaveAsXml, SaveAsCsv; R Report.SaveAs Xml; M Media.ExportStream;
//   P, CSV, FIX an XMLport as Xml, VariableText, FixedText; N no first writer. A + behind a code is the long form (2000 characters).
// BC versions: 27, 28, 29

table 66970 "XWM Rec"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(2; Txt; Text[2048]) { }
        field(3; Pic; Media) { }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

query 66970 "XWM Query"
{
    QueryType = Normal;

    elements
    {
        dataitem(Rec; "XWM Rec")
        {
            column(PK; PK) { }
            column(Txt; Txt) { }
        }
    }
}

report 66970 "XWM Report"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Line; "XWM Rec")
        {
            column(Txt; Txt) { }
        }
    }
}

xmlport 66970 "XWM Port"
{
    Direction = Export;
    Format = Xml;

    schema
    {
        textelement(port)
        {
            tableelement(Rec; "XWM Rec")
            {
                fieldelement(Txt; Rec.Txt) { }
            }
        }
    }
}

xmlport 66971 "XWM Csv Port"
{
    Direction = Export;
    Format = VariableText;

    schema
    {
        textelement(port)
        {
            tableelement(Rec; "XWM Rec")
            {
                fieldelement(Txt; Rec.Txt) { }
            }
        }
    }
}

xmlport 66972 "XWM Fixed Port"
{
    Direction = Export;
    Format = FixedText;

    schema
    {
        textelement(port)
        {
            tableelement(Rec; "XWM Rec")
            {
                fieldelement(Txt; Rec.Txt) { Width = 5; }
            }
        }
    }
}

xmlport 66973 "XWM Long Fixed Port"
{
    Direction = Export;
    Format = FixedText;

    schema
    {
        textelement(port)
        {
            tableelement(Rec; "XWM Rec")
            {
                fieldelement(Txt; Rec.Txt) { Width = 2000; }
            }
        }
    }
}

codeunit 66970 "XWM Writers"
{
    var
        Assert: Codeunit Assert;
        Alones: Dictionary of [Text, Text];
        Buffer: Text;
        Position: Integer;

    procedure Writer(Index: Integer): Text
    begin
        exit(SelectStr(Index, 'W,B,D8,Dw,D16,Do,E,Co,Tx,Cd,Pi,At,Q,QC,R,M,P,CSV,FIX'));
    end;

    procedure WriterCount(): Integer
    begin
        exit(19);
    end;

    local procedure Payload(Long: Boolean; Short: Text): Text
    var
        Builder: TextBuilder;
        I: Integer;
    begin
        if not Long then
            exit(Short);
        for I := 1000 to 1499 do
            Builder.Append('p' + CopyStr(Format(I, 0, 9), 2));
        exit(Builder.ToText());
    end;

    // The one row every writer of table data reads.
    local procedure Data(Long: Boolean)
    var
        Rec: Record "XWM Rec";
    begin
        Rec.DeleteAll();
        Rec.PK := 5;
        Rec.Txt := CopyStr(Payload(Long, 'q'), 1, MaxStrLen(Rec.Txt));
        Rec.Insert();
    end;

    local procedure Declared(Encoding: Text; Long: Boolean; var Doc: XmlDocument)
    var
        Root: Text;
    begin
        Root := '<r/>';
        if Long then
            Root := '<r>' + Payload(true, '') + '</r>';
        XmlDocument.ReadFrom('<?xml version="1.0" encoding="' + Encoding + '"?>' + Root, Doc);
    end;

    procedure Write(Code: Text; Long: Boolean; var Target: OutStream)
    var
        Media: Record "XWM Rec";
        Source: Codeunit "Temp Blob";
        SourceOut: OutStream;
        SourceIn: InStream;
        Doc: XmlDocument;
        Options: XmlWriteOptions;
        Q: Query "XWM Query";
        Number: Integer;
    begin
        if CopyStr(Code, 1, 1) in ['n', 'o', 'x'] then begin
            WriteNode(CopyStr(Code, 1, 1), CopyStr(Code, 2), Long, Target);
            exit;
        end;
        Data(Long);
        case Code of
            'W':
                Target.WriteText(Payload(Long, 'AB'));
            'B':
                begin
                    Number := 1094861636;
                    Target.Write(Number);
                end;
            'D8':
                begin
                    Declared('utf-8', Long, Doc);
                    Doc.WriteTo(Target);
                end;
            'Dw':
                begin
                    Declared('windows-1252', Long, Doc);
                    Doc.WriteTo(Target);
                end;
            'D16':
                begin
                    Declared('utf-16', Long, Doc);
                    Doc.WriteTo(Target);
                end;
            'Do':
                begin
                    Declared('utf-8', Long, Doc);
                    Options.PreserveWhitespace(true);
                    Doc.WriteTo(Options, Target);
                end;
            'E':
                XmlElement.Create('e', '', Payload(Long, 'v')).WriteTo(Target);
            'Co':
                XmlComment.Create(Payload(Long, 'c')).WriteTo(Target);
            'Tx':
                XmlText.Create(Payload(Long, 't')).WriteTo(Target);
            'Cd':
                XmlCData.Create(Payload(Long, 'd')).WriteTo(Target);
            'Pi':
                XmlProcessingInstruction.Create('i', Payload(Long, 'n')).WriteTo(Target);
            'At':
                XmlAttribute.Create('a', Payload(Long, 'u')).WriteTo(Target);
            'Q':
                Q.SaveAsXml(Target);
            'QC':
                Q.SaveAsCsv(Target);
            'R':
                Report.SaveAs(Report::"XWM Report", '', ReportFormat::Xml, Target);
            'M':
                begin
                    Source.CreateOutStream(SourceOut);
                    SourceOut.WriteText(Payload(Long, 'MEDIA'));
                    Source.CreateInStream(SourceIn);
                    Media.Pic.ImportStream(SourceIn, 'm', 'text/plain');
                    Media.Pic.ExportStream(Target);
                end;
            'P':
                Xmlport.Export(Xmlport::"XWM Port", Target);
            'CSV':
                Xmlport.Export(Xmlport::"XWM Csv Port", Target);
            'FIX':
                if Long then
                    Xmlport.Export(Xmlport::"XWM Long Fixed Port", Target)
                else
                    Xmlport.Export(Xmlport::"XWM Fixed Port", Target);
        end;
    end;

    // A node through XmlNode (n), through its own type with XmlWriteOptions.PreserveWhitespace (o), or both (x).
    local procedure WriteNode(NodeForm: Text; Code: Text; Long: Boolean; var Target: OutStream)
    var
        N: XmlNode;
        Options: XmlWriteOptions;
        Value: Text;
    begin
        Value := 'v';
        if Long then
            Value := PadStr('', 2000, 'v');
        Options.PreserveWhitespace(true);
        case Code of
            'E':
                N := XmlElement.Create('e', '', Value).AsXmlNode();
            'Co':
                N := XmlComment.Create(Value).AsXmlNode();
            'Tx':
                N := XmlText.Create(Value).AsXmlNode();
            'Cd':
                N := XmlCData.Create(Value).AsXmlNode();
            'Pi':
                N := XmlProcessingInstruction.Create('i', Value).AsXmlNode();
            'At':
                N := XmlAttribute.Create('a', Value).AsXmlNode();
        end;
        case NodeForm of
            'n':
                N.WriteTo(Target);
            'x':
                N.WriteTo(Options, Target);
            'o':
                case Code of
                    'E':
                        N.AsXmlElement().WriteTo(Options, Target);
                    'Co':
                        N.AsXmlComment().WriteTo(Options, Target);
                    'Tx':
                        N.AsXmlText().WriteTo(Options, Target);
                    'Cd':
                        N.AsXmlCData().WriteTo(Options, Target);
                    'Pi':
                        N.AsXmlProcessingInstruction().WriteTo(Options, Target);
                end;
        end;
    end;

    // One character for each byte: the byte itself when it is printable, else the character 256 above it.
    procedure Bytes(var InS: InStream): Text
    var
        Builder: TextBuilder;
        Value: Byte;
        C: Char;
    begin
        while not InS.EOS() do begin
            InS.Read(Value);
            C := Value;
            if (Value < 32) or (Value > 125) then
                C := 256 + Value;
            Builder.Append(Format(C));
        end;
        exit(Builder.ToText());
    end;

    procedure MarkLength(Data: Text): Integer
    begin
        if CopyStr(Data, 1, 3) = High(239) + High(187) + High(191) then
            exit(3);
        if CopyStr(Data, 1, 2) = High(255) + High(254) then
            exit(2);
        exit(0);
    end;

    local procedure High(Value: Integer): Text
    var
        C: Char;
    begin
        C := 256 + Value;
        exit(Format(C));
    end;

    // What one writer alone puts into an empty Blob.
    procedure Alone(Code: Text; Long: Boolean): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        AloneKey: Text;
    begin
        AloneKey := Code + Format(Long);
        if not Alones.ContainsKey(AloneKey) then begin
            TempBlob.CreateOutStream(OutS);
            Write(Code, Long, OutS);
            TempBlob.CreateInStream(InS);
            Alones.Add(AloneKey, Bytes(InS));
        end;
        exit(Alones.Get(AloneKey));
    end;

    // The stored bytes by the rules in the header: first writer (none for N), second writer, WriteText('ZZ').
    procedure Expected(A: Text; LongA: Boolean; B: Text; LongB: Boolean): Text
    begin
        Buffer := '';
        Position := 0;
        if A <> 'N' then
            Apply(A, LongA);
        Apply(B, LongB);
        Apply('Z', false);
        exit(Buffer);
    end;

    // Two OutStreams of one File have a position each, both 0 at the start. The first writers (none for N) use stream 1, the
    // second writer uses stream Via, WriteText('ZZ') uses stream Marker (0 for none).
    procedure ExpectedTwoStreams(First: Text; Second: Text; Via: Integer; Marker: Integer): Text
    var
        Positions: array[2] of Integer;
        Name: Text;
    begin
        Buffer := '';
        Position := 0;
        if First <> 'N' then
            foreach Name in First.Split('+') do
                Apply(Name, false);
        Positions[1] := Position;
        Position := Positions[Via];
        Apply(Second, false);
        Positions[Via] := Position;
        if Marker <> 0 then begin
            Position := Positions[Marker];
            Apply('Z', false);
        end;
        exit(Buffer);
    end;

    local procedure Apply(Code: Text; Long: Boolean)
    var
        Data: Text;
        Mark: Integer;
    begin
        if Code = 'Z' then
            Data := 'ZZ'
        else
            Data := Alone(Code, Long);
        Mark := MarkLength(Data);
        // A report keeps its mark at every position.
        if (Position <> 0) and (Code <> 'R') then begin
            Data := CopyStr(Data, Mark + 1);
            Mark := 0;
        end;
        // For a document: the number of bytes of its declaration behind the mark.
        case Code of
            'D8':
                Document(Data, Mark + 40);
            'Dw':
                Document(Data, Mark + 47);
            'D16':
                Document(Data, Mark + 82);
            'Do':
                Document(Data, Mark + 38);
            else
                Over(Data);
        end;
        case Code of
            'W', 'B', 'At', 'nAt', 'xAt', 'Z':
                Position += StrLen(Data);
            'P', 'CSV', 'FIX':
                Position := StrLen(Buffer);
        end;
    end;

    local procedure Over(Data: Text)
    begin
        Buffer := CopyStr(Buffer, 1, Position) + Data + CopyStr(Buffer, Position + StrLen(Data) + 1);
    end;

    local procedure Document(Data: Text; Head: Integer)
    begin
        Over(CopyStr(Data, 1, Head));
        Position := StrLen(Buffer);
        Buffer += CopyStr(Data, Head + 1);
    end;

    procedure AssertCell(Claim: Text; A: Text; B: Text; Want: Text; Got: Text)
    var
        Same: Boolean;
        At: Integer;
    begin
        if (A = 'R') or (B = 'R') then
            Same := (Abs(StrLen(Got) - StrLen(Want)) <= 4) and (CopyStr(Got, 1, 60) = CopyStr(Want, 1, 60)) and
              (CopyStr(Got, StrLen(Got) - 15) = CopyStr(Want, StrLen(Want) - 15))
        else
            Same := Got = Want;
        if Same then
            exit;
        At := 1;
        while (At < StrLen(Got)) and (CopyStr(Got, At, 1) = CopyStr(Want, At, 1)) do
            At += 1;
        Assert.Fail(StrSubstNo('%1: expected %2 bytes, got %3; first difference at %4: expected "%5", got "%6"',
          Claim, StrLen(Want), StrLen(Got), At, CopyStr(Want, At, 30), CopyStr(Got, At, 30)));
    end;

    local procedure Form(Code: Text; Long: Boolean): Text
    begin
        if Long then
            exit(Code + '+');
        exit(Code);
    end;

    // A chain is writer codes joined with +, each with an L behind it for the long form; Z is WriteText('ZZ').
    procedure WriteChain(Chain: Text; var Target: OutStream)
    var
        Name: Text;
    begin
        foreach Name in Chain.Split('+') do
            case true of
                Name = 'Z':
                    Target.WriteText('ZZ');
                Name.EndsWith('L'):
                    Write(CopyStr(Name, 1, StrLen(Name) - 1), true, Target);
                else
                    Write(Name, false, Target);
            end;
    end;

    // The stored bytes of a chain by the rules in the header.
    procedure AssertChain(Claim: Text; Chain: Text; Got: Text)
    var
        Names: List of [Text];
        Name: Text;
        ReportCell: Text;
    begin
        Names := Chain.Split('+');
        Buffer := '';
        Position := 0;
        ReportCell := 'N';
        foreach Name in Names do
            if Name.EndsWith('L') then
                Apply(CopyStr(Name, 1, StrLen(Name) - 1), true)
            else
                Apply(Name, false);
        if Names.Contains('R') or Names.Contains('RL') then
            ReportCell := 'R';
        AssertCell(Claim, ReportCell, 'N', Buffer, Got);
    end;

    local procedure BlobChain(Chain: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS);
        WriteChain(Chain, OutS);
        TempBlob.CreateInStream(InS);
        AssertChain(Chain, Chain, Bytes(InS));
    end;

    // Every chain of the first writers (none for N), one node in one form and WriteText: the node once, twice, and a long node
    // before a short one. SaveAsCsv closes a File stream, so it is no first writer on a File.
    procedure NodeChains(NodeForm: Text; ToFile: Boolean) Chains: List of [Text]
    var
        First: Text;
        Node: Text;
        Prefix: Text;
        Nodes: Text;
    begin
        Nodes := 'E,Co,Tx,Cd,Pi,At';
        if NodeForm = 'o' then
            Nodes := 'E,Co,Tx,Cd,Pi';
        foreach First in
            'N,W,WL,B,D8,D8L,Dw,DwL,D16,D16L,Do,DoL,E,EL,Co,CoL,Tx,TxL,Cd,CdL,Pi,PiL,At,AtL,Q,QL,QC,QCL,R,RL,M,ML,P,PL,CSV,CSVL,FIX,FIXL,W+Q,W+QL,W+R,W+M,W+QC,Q+W,Q+Q,Dw+Q'.Split(',')
        do
            if not (ToFile and (First in ['QC', 'QCL', 'W+QC'])) then
                foreach Node in Nodes.Split(',') do begin
                    Prefix := '';
                    if First <> 'N' then
                        Prefix := First + '+';
                    Chains.Add(Prefix + NodeForm + Node + '+Z');
                    Chains.Add(Prefix + NodeForm + Node + '+' + NodeForm + Node + '+Z');
                    Chains.Add(Prefix + NodeForm + Node + 'L+' + NodeForm + Node + '+Z');
                end;
    end;

    procedure BlobNodes(NodeForm: Text)
    var
        Chain: Text;
    begin
        foreach Chain in NodeChains(NodeForm, false) do
            BlobChain(Chain);
    end;

    // SaveAsCsv behind every pair of writers, then WriteText.
    procedure BlobCsvBehindPairs()
    var
        A: Integer;
        B: Integer;
    begin
        for A := 1 to WriterCount() do
            for B := 1 to WriterCount() do begin
                BlobChain(Writer(A) + '+' + Writer(B) + '+QC+Z');
                BlobChain(Writer(A) + 'L+' + Writer(B) + '+QC+Z');
            end;
    end;

    // One claim for each second writer and for each length of the two writers. N and B have no long form.
    procedure BlobRow(A: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        B: Text;
        I: Integer;
        Pass: Integer;
        LongA: Boolean;
        LongB: Boolean;
    begin
        for Pass := 0 to 3 do
            for I := 1 to WriterCount() do begin
                B := Writer(I);
                LongB := Pass mod 2 = 1;
                LongA := Pass > 1;
                if not ((LongB and (B = 'B')) or (LongA and ((A = 'N') or (A = 'B')))) then begin
                    Clear(TempBlob);
                    TempBlob.CreateOutStream(OutS);
                    if A <> 'N' then
                        Write(A, LongA, OutS);
                    Write(B, LongB, OutS);
                    OutS.WriteText('ZZ');
                    TempBlob.CreateInStream(InS);
                    AssertCell(Form(A, LongA) + ',' + Form(B, LongB), A, B, Expected(A, LongA, B, LongB), Bytes(InS));
                end;
            end;
    end;
}
