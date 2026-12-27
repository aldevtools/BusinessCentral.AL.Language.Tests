// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-outstream-method
// Scope: in-scope
// Fixtures used: codeunit 96754 "XWP Cells" (al-language, XmlWriteToPositionObjects.al).
// Probe (al-runner issue 10603): XmlDocument.WriteTo to the OutStream of a File, on an empty file and over 200 bytes. Measured on
//   BC 28.5. The position rule is the one of a Temp Blob stream. The notation of the bytes is described in
//   XmlWriteToPositionObjects.al; first is File.Len after the WriteTo and filepos is File.Pos at that moment.
// BC versions: 27, 28, 29

codeunit 98606 "XWP File Position Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cells: Codeunit "XWP Cells";

    [Test]
    procedure File_Windows1252_NoLaterWrite()
    // [SCENARIO] Only the document in a File.
    begin
        Is(52, 52, D('windows-1252') + NL() + '<r />', OnFile('P', 'windows-1252', '', '', ''));
    end;

    [Test]
    procedure File_Windows1252_WriteText()
    // [SCENARIO] WriteText behind the document.
    begin
        Is(52, 52, D('windows-1252') + NL() + 'ABC/>', OnFile('P', 'windows-1252', '', '', 'W'));
    end;

    [Test]
    procedure File_LineFeedWindows1252_WriteText()
    // [SCENARIO] Line feed behind the declaration in the source.
    begin
        Is(54, 54, D('windows-1252') + NL() + 'ABCr />', OnFile('L', 'windows-1252', '', '', 'W'));
    end;

    [Test]
    procedure File_Utf16_WriteText()
    // [SCENARIO] utf-16 in a File.
    begin
        Is(94, 94, '{FF}{FE}' + Cells.W16(D('utf-16') + '|') + 'ABC{00}' + Cells.W16(' />'), OnFile('P', 'utf-16', '', '', 'W'));
    end;

    [Test]
    procedure File_BuiltIso88591_WriteText()
    // [SCENARIO] A built iso-8859-1 declaration.
    begin
        Is(64, 64, '<?xml version="1.0" encoding="iso-8859-1" standalone=""?>\r\nABC/>', OnFile('X', 'iso-8859-1', '', '', 'W'));
    end;

    [Test]
    procedure File_Utf8_WriteText()
    // [SCENARIO] utf-8 in a File.
    begin
        Is(48, 48, B() + D('utf-8') + NL() + 'ABC/>', OnFile('P', 'utf-8', '', '', 'W'));
    end;

    [Test]
    procedure File_NoDeclaration_WriteText()
    // [SCENARIO] No declaration: the next write goes to the start.
    begin
        Is(48, 48, 'ABC' + D('utf-8') + NL() + '<r />', OnFile('N', '', '', '', 'W'));
    end;

    [Test]
    procedure File_TwoDocuments_Windows1252()
    // [SCENARIO] Two documents through the File's OutStream.
    begin
        IsOfLength(52, 52, 104, D('windows-1252') + NL() + D('windows-1252') + NL() + 'ABCcond />', OnFile('P', 'windows-1252', 'P', 'windows-1252', 'W'));
    end;

    [Test]
    procedure File_Old200_Windows1252()
    // [SCENARIO] Over 200 bytes in a File.
    begin
        Is(205, 205, D('windows-1252') + NL() + 'hij' + Cells.Old(150) + 'ABC/>', OverFile('P', 'windows-1252'));
    end;

    [Test]
    procedure File_Old200_Utf8()
    // [SCENARIO] utf-8 over 200 bytes.
    begin
        Is(205, 205, B() + D('utf-8') + NL() + 'defghij' + Cells.Old(150) + 'ABC/>', OverFile('P', 'utf-8'));
    end;

    [Test]
    procedure File_Old200_BuiltUtf8()
    // [SCENARIO] A built utf-8 declaration over 200 bytes.
    begin
        Is(205, 205, B() + '<?xml version="1.0" encoding="utf-8" standalone=""?>\r\nhij' + Cells.Old(140) + 'ABC/>', OverFile('X', 'utf-8'));
    end;

    [Test]
    procedure File_Old200_NoDeclaration()
    // [SCENARIO] No declaration over 200 bytes.
    begin
        Is(200, 48, 'ABC' + D('utf-8') + NL() + '<r />ij' + Cells.Old(150), OverFile('N', ''));
    end;

    [Test]
    procedure File_Old200_XmlElement()
    // [SCENARIO] An XmlElement over 200 bytes.
    begin
        Is(200, 8, 'ABC<r />ij' + Cells.Old(190), OverFile('E', ''));
    end;

    // The file ends as long as it was after the first WriteTo.
    local procedure Is(First: Integer; FilePos: Integer; Bytes: Text; Actual: Text)
    begin
        IsOfLength(First, FilePos, First, Bytes, Actual);
    end;

    local procedure IsOfLength(First: Integer; FilePos: Integer; Length: Integer; Bytes: Text; Actual: Text)
    begin
        Assert.AreEqual(StrSubstNo('first=%1 filepos=%2 file=%3:', First, FilePos, Length) + Bytes, Actual, 'BC 28.5 wrote these bytes');
    end;

    // A new file: the document, a second document when Form2 is given, then How.
    local procedure OnFile(Form: Text; Encoding: Text; Form2: Text; Encoding2: Text; How: Text): Text
    var
        F: File;
        OutS: OutStream;
        Path: Text;
        First: Integer;
        FilePos: Integer;
    begin
        Path := CreateEmpty(F);
        F.CreateOutStream(OutS);
        Cells.WriteDoc(Form, Encoding, 'r', OutS);
        First := F.Len();
        FilePos := F.Pos();
        if Form2 <> '' then
            Cells.WriteDoc(Form2, Encoding2, 'second', OutS);
        Cells.Next(How, OutS);
        F.Close();
        exit(ReadBack(Path, First, FilePos));
    end;

    // A file with 200 old bytes: a new OutStream from the start writes the document, then ABC.
    local procedure OverFile(Form: Text; Encoding: Text): Text
    var
        F: File;
        Old: OutStream;
        OutS: OutStream;
        Path: Text;
        First: Integer;
        FilePos: Integer;
    begin
        Path := CreateEmpty(F);
        F.CreateOutStream(Old);
        Old.WriteText(Cells.Old(200));
        F.Seek(0);
        F.CreateOutStream(OutS);
        Cells.WriteDoc(Form, Encoding, 'r', OutS);
        First := F.Len();
        FilePos := F.Pos();
        Cells.Next('W', OutS);
        F.Close();
        exit(ReadBack(Path, First, FilePos));
    end;

    local procedure CreateEmpty(var F: File) Path: Text
    begin
        Path := TemporaryPath() + 'xwp-position.bin';
        if File.Exists(Path) then
            File.Erase(Path);
        F.Create(Path);
    end;

    local procedure ReadBack(Path: Text; First: Integer; FilePos: Integer) Result: Text
    var
        F: File;
        InS: InStream;
    begin
        F.Open(Path);
        F.CreateInStream(InS);
        Result := StrSubstNo('first=%1 filepos=%2 file=%3:%4', First, FilePos, F.Len(), Cells.Show(InS));
        F.Close();
        File.Erase(Path);
    end;

    local procedure D(Encoding: Text): Text
    begin
        exit('<?xml version="1.0" encoding="' + Encoding + '"?>');
    end;

    local procedure B(): Text
    begin
        exit('{EF}{BB}{BF}');
    end;

    local procedure NL(): Text
    begin
        exit('\r\n');
    end;
}
