// Scope: in-scope
// Fixtures used: codeunit 66970 "XWM Writers" (al-language, XmlWriteMatrixObjects.al; rules and notation in its header).
// Probe (al-runner issue 10603): the writer matrix on the OutStream of a File. Every pair gives the bytes of the Blob rules, except
//   behind Query.SaveAsCsv, which closes the File stream. A report or Media.ExportStream behind it ends in a CLR exception that
//   asserterror cannot catch; those two pairs are asserted on a Blob only. Measured on BC 28.5.
// BC versions: 27, 28, 29

codeunit 98870 "XWM File Matrix Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Writers: Codeunit "XWM Writers";
        Paths: Integer;
        NotWritableErr: Label 'Unable to write data to stream.', Locked = true;
        WriteModeErr: Label 'The current setting of the WriteMode property is incompatible with the operation.', Locked = true;
        ContextErr: Label 'The requested operation cannot be performed in this context.', Locked = true;

    [Test]
    procedure File_BehindNothing_EverySecondWriter()
    begin
        FileRow('N');
    end;

    [Test]
    procedure File_BehindWriteText_EverySecondWriter()
    begin
        FileRow('W');
    end;

    [Test]
    procedure File_BehindWriteInteger_EverySecondWriter()
    begin
        FileRow('B');
    end;

    [Test]
    procedure File_BehindXmlAttribute_EverySecondWriter()
    begin
        FileRow('At');
    end;

    [Test]
    procedure File_BehindUtf8Document_EverySecondWriter()
    begin
        FileRow('D8');
    end;

    [Test]
    procedure File_BehindWindows1252Document_EverySecondWriter()
    begin
        FileRow('Dw');
    end;

    [Test]
    procedure File_BehindUtf16Document_EverySecondWriter()
    begin
        FileRow('D16');
    end;

    [Test]
    procedure File_BehindDocumentWithWriteOptions_EverySecondWriter()
    begin
        FileRow('Do');
    end;

    [Test]
    procedure File_BehindXmlElement_EverySecondWriter()
    begin
        FileRow('E');
    end;

    [Test]
    procedure File_BehindXmlComment_EverySecondWriter()
    begin
        FileRow('Co');
    end;

    [Test]
    procedure File_BehindXmlText_EverySecondWriter()
    begin
        FileRow('Tx');
    end;

    [Test]
    procedure File_BehindXmlCData_EverySecondWriter()
    begin
        FileRow('Cd');
    end;

    [Test]
    procedure File_BehindXmlProcessingInstruction_EverySecondWriter()
    begin
        FileRow('Pi');
    end;

    [Test]
    procedure File_BehindQueryXml_EverySecondWriter()
    begin
        FileRow('Q');
    end;

    [Test]
    procedure File_BehindReportXml_EverySecondWriter()
    begin
        FileRow('R');
    end;

    [Test]
    procedure File_BehindMediaExportStream_EverySecondWriter()
    begin
        FileRow('M');
    end;

    [Test]
    procedure File_BehindXmlPortXml_EverySecondWriter()
    begin
        FileRow('P');
    end;

    [Test]
    procedure File_BehindXmlPortVariableText_EverySecondWriter()
    begin
        FileRow('CSV');
    end;

    [Test]
    procedure File_BehindXmlPortFixedText_EverySecondWriter()
    begin
        FileRow('FIX');
    end;

    [Test]
    procedure File_Node_ThroughXmlNode()
    begin
        FileNodes('n');
    end;

    [Test]
    procedure File_Node_WithOptions()
    begin
        FileNodes('o');
    end;

    [Test]
    procedure File_Node_ThroughXmlNodeWithOptions()
    begin
        FileNodes('x');
    end;

    [Test]
    procedure File_QueryCsvAlone_StoresTheBlobBytes()
    // [SCENARIO] SaveAsCsv into a File: Close and reading it back give the same bytes as into a Blob.
    var
        F: File;
        OutS: OutStream;
        Path: Text;
    begin
        Create(F, OutS, Path);
        Writers.Write('QC', false, OutS);
        Assert.AreEqual(Writers.Alone('QC', false), CloseAndRead(F, Path), 'QC');
    end;

    [Test]
    procedure File_BehindQueryCsv_TheNextWriteFails()
    // [SCENARIO] SaveAsCsv closes the File stream; the error text of the next write depends on its writer.
    begin
        AfterCsv('W', NotWritableErr);
        AfterCsv('B', NotWritableErr);
        AfterCsv('At', NotWritableErr);
        AfterCsv('D8', WriteModeErr);
        AfterCsv('Dw', WriteModeErr);
        AfterCsv('D16', WriteModeErr);
        AfterCsv('Do', WriteModeErr);
        AfterCsv('Q', WriteModeErr);
        AfterCsv('QC', WriteModeErr);
        AfterCsv('P', WriteModeErr);
        AfterCsv('CSV', WriteModeErr);
        AfterCsv('FIX', WriteModeErr);
        AfterCsv('E', ContextErr);
        AfterCsv('Co', ContextErr);
        AfterCsv('Tx', ContextErr);
        AfterCsv('Cd', ContextErr);
        AfterCsv('Pi', ContextErr);
    end;

    local procedure AfterCsv(B: Text; ErrorText: Text)
    var
        F: File;
        OutS: OutStream;
        Path: Text;
    begin
        Create(F, OutS, Path);
        Writers.Write('QC', false, OutS);
        asserterror Writers.Write(B, false, OutS);
        Assert.ExpectedError(ErrorText);
        CloseAndRead(F, Path);
    end;

    // As BlobRow of codeunit 97650. With SaveAsCsv as the second writer the third write fails.
    local procedure FileRow(A: Text)
    var
        F: File;
        OutS: OutStream;
        Path: Text;
        B: Text;
        Claim: Text;
        I: Integer;
        Pass: Integer;
        LongA: Boolean;
        LongB: Boolean;
    begin
        for Pass := 0 to 3 do
            for I := 1 to Writers.WriterCount() do begin
                B := Writers.Writer(I);
                LongB := Pass mod 2 = 1;
                LongA := Pass > 1;
                if not ((LongB and (B = 'B')) or (LongA and ((A = 'N') or (A = 'B') or (B = 'QC')))) then begin
                    Claim := StrSubstNo('File %1,%2, long %3 %4', A, B, LongA, LongB);
                    Create(F, OutS, Path);
                    if A <> 'N' then
                        Writers.Write(A, LongA, OutS);
                    Writers.Write(B, LongB, OutS);
                    if B = 'QC' then begin
                        asserterror OutS.WriteText('ZZ');
                        Assert.ExpectedError(NotWritableErr);
                        CloseAndRead(F, Path);
                    end else begin
                        OutS.WriteText('ZZ');
                        Writers.AssertCell(Claim, A, B, Writers.Expected(A, LongA, B, LongB), CloseAndRead(F, Path));
                    end;
                end;
            end;
    end;

    // The chains of BlobNodes on a File.
    local procedure FileNodes(NodeForm: Text)
    var
        F: File;
        OutS: OutStream;
        Path: Text;
        Chain: Text;
    begin
        foreach Chain in Writers.NodeChains(NodeForm, true) do begin
            Create(F, OutS, Path);
            Writers.WriteChain(Chain, OutS);
            Writers.AssertChain('File ' + Chain, Chain, CloseAndRead(F, Path));
        end;
    end;

    local procedure Create(var F: File; var OutS: OutStream; var Path: Text)
    begin
        Paths += 1;
        Path := TemporaryPath() + 'xwm-matrix-' + Format(Paths, 0, 9) + '.bin';
        if File.Exists(Path) then
            File.Erase(Path);
        F.Create(Path);
        F.CreateOutStream(OutS);
    end;

    local procedure CloseAndRead(var F: File; Path: Text) Result: Text
    var
        InS: InStream;
    begin
        F.Close();
        F.Open(Path);
        F.CreateInStream(InS);
        Result := Writers.Bytes(InS);
        F.Close();
        File.Erase(Path);
    end;
}
