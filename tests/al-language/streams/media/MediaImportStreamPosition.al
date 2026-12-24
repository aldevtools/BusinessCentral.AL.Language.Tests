// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-importstream-method
// Scope: in-scope
// Fixtures used: self-contained table 77654, reports 77656 and 77657 (layout reports/LtSrsWord.docx), codeunit 77655,
//        resources session/res/msp/
// Probe: aldevtools/BusinessCentral.AL.Runner#10777. Continues MediaImportMimeSignatures.al: where the InStream stands after
//        Media.ImportStream and MediaSet.ImportStream.
// Facts (BC 27.5, 28.5): the import never moves the InStream. Position and EOS are the same after it, for an import that succeeds
//        (used result and statement form) and for one that fails (used result and asserterror), for Media and MediaSet, with 2 and 3
//        arguments, for image/png and text/plain, for a Temp Blob, a Blob field and an HttpContent, unread and partly read. The next
//        read gets the byte at that position, and a second import gets the same bytes again. The same holds for the 4-argument form,
//        for image/jpeg, a Word type, application/octet-stream and application/pdf, and for a resource and a Report.SaveAs Xml
//        source (a File source: tests/al-language-onprem, MediaImportStreamPositionFile.al). The 4-argument form checks the bytes
//        under a picture MIME type; with an empty MIME type a picture file name extension makes it check them.
//        It also holds for an InStream over a Report.SaveAs Pdf or Word output, imported with an empty MIME type, and for a
//        partly read Xml output imported into a MediaSet: CopyStream afterwards copies everything from the position on.
// Measured: BC 27.5 and 28.5 (standalone apps; the cells added last on BC 28.5); the corpus CI legs run BC 27, 28 and 29.
// BC 29: the failed imports are not asserted there, for the reason given in MediaImportMimeValidation.al (Linux suspect).
// BC versions: 27, 28, 29

table 77654 "LT MSP Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Pic2; Media) { }
        field(4; Pics; MediaSet) { }
        field(5; Src; Blob) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

report 77656 "LT MSP Report"
{
    UsageCategory = None;
    ProcessingOnly = false;

    dataset
    {
        dataitem(Number; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(N; Number) { }
        }
    }
}

report 77657 "LT MSP Word Report"
{
    UsageCategory = None;
    DefaultRenderingLayout = MspWord;

    dataset
    {
        dataitem(Number; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(N; Number) { }
        }
    }
    rendering
    {
        layout(MspWord)
        {
            Type = Word;
            LayoutFile = './reports/LtSrsWord.docx';
        }
    }
}

codeunit 77655 "LT MSP Position"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Png: Label 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGBgAAAABQABpfZFQAAAAABJRU5ErkJggg==', Locked = true;
        // the bytes of 'hello not a picture'
        NoPicture: Label 'aGVsbG8gbm90IGEgcGljdHVyZQ==', Locked = true;

    local procedure NewRow(var Row: Record "LT MSP Row")
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Insert();
    end;

    // An InStream over 'xxx' (when Skip is true, and then read past it) followed by the payload.
    local procedure StreamOf(var TempBlob: Codeunit "Temp Blob"; var InS: InStream; Payload: Text; Skip: Boolean)
    var
        Base64: Codeunit "Base64 Convert";
        OutS: OutStream;
        Skipped: Byte;
        I: Integer;
    begin
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        if Skip then
            OutS.WriteText('xxx');
        Base64.FromBase64(Payload, OutS);
        TempBlob.CreateInStream(InS);
        if Skip then
            for I := 1 to 3 do
                InS.Read(Skipped);
    end;

    // Position and EOS are what they were, and the next read gets the byte there.
    local procedure AssertNotMoved(var InS: InStream; Position: Integer; FirstByte: Integer; Cell: Text)
    var
        B: Byte;
        Got: Integer;
    begin
        Assert.AreEqual(Position, InS.Position, Cell + ': position');
        Assert.IsFalse(InS.EOS, Cell + ': EOS');
        InS.Read(B);
        Got := B;
        Assert.AreEqual(FirstByte, Got, Cell + ': next byte');
    end;

    // Expect: after a successful Media.ImportStream with 3 arguments the position is 1, or 4 for a partly read stream.
    [Test]
    procedure ImportStream_Success_UsedResult_KeepsPosition()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, Png, false);
        Id := Row.Pic.ImportStream(InS, 'd', 'image/png');
        Assert.IsFalse(IsNullGuid(Id), 'unread: imported');
        AssertNotMoved(InS, 1, 137, 'unread');

        StreamOf(TempBlob, InS, Png, true);
        Id := Row.Pic.ImportStream(InS, 'd', 'image/png');
        Assert.IsFalse(IsNullGuid(Id), 'partly read: imported');
        AssertNotMoved(InS, 4, 137, 'partly read');
    end;

    // Expect: the statement form leaves the position where it was.
    [Test]
    procedure ImportStream_Success_Statement_KeepsPosition()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, Png, false);
        Row.Pic.ImportStream(InS, 'd', 'image/png');
        AssertNotMoved(InS, 1, 137, 'unread');

        StreamOf(TempBlob, InS, Png, true);
        Row.Pic.ImportStream(InS, 'd', 'image/png');
        AssertNotMoved(InS, 4, 137, 'partly read');
    end;

    // Expect: MediaSet.ImportStream with 2 and 3 arguments, Media.ImportStream with 2 arguments and a text/plain import keep the position.
    [Test]
    procedure ImportStream_Success_OtherForms_KeepPosition()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, Png, true);
        Id := Row.Pics.ImportStream(InS, 'd', 'image/png');
        Assert.IsFalse(IsNullGuid(Id), 'set, 3 arguments: imported');
        AssertNotMoved(InS, 4, 137, 'set, 3 arguments');

        StreamOf(TempBlob, InS, Png, true);
        Id := Row.Pics.ImportStream(InS, 'd');
        Assert.IsFalse(IsNullGuid(Id), 'set, 2 arguments: imported');
        AssertNotMoved(InS, 4, 137, 'set, 2 arguments');

        StreamOf(TempBlob, InS, Png, true);
        Id := Row.Pic.ImportStream(InS, 'd');
        Assert.IsFalse(IsNullGuid(Id), 'media, 2 arguments: imported');
        AssertNotMoved(InS, 4, 137, 'media, 2 arguments');

        StreamOf(TempBlob, InS, NoPicture, true);
        Id := Row.Pic.ImportStream(InS, 'd', 'text/plain');
        Assert.IsFalse(IsNullGuid(Id), 'text/plain: imported');
        AssertNotMoved(InS, 4, 104, 'text/plain');
    end;

    // Expect: an InStream of a Blob field and one that HttpContent.ReadAs gave keep the position.
    [Test]
    procedure ImportStream_Success_OtherSources_KeepPosition()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        Base64: Codeunit "Base64 Convert";
        Content: HttpContent;
        OutS: OutStream;
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        Row.Src.CreateOutStream(OutS);
        Base64.FromBase64(Png, OutS);
        Row.Modify();
        Row.CalcFields(Src);
        Row.Src.CreateInStream(InS);
        Id := Row.Pic.ImportStream(InS, 'd', 'image/png');
        Assert.IsFalse(IsNullGuid(Id), 'Blob field: imported');
        AssertNotMoved(InS, 1, 137, 'Blob field');

        StreamOf(TempBlob, InS, Png, false);
        Content.WriteFrom(InS);
        Content.ReadAs(InS);
        Id := Row.Pic.ImportStream(InS, 'd', 'image/png');
        Assert.IsFalse(IsNullGuid(Id), 'HttpContent: imported');
        AssertNotMoved(InS, 1, 137, 'HttpContent');
    end;

    // Expect: a second import of the same InStream stores the same 19 bytes as the first one.
    [Test]
    procedure ImportStream_Success_SecondImport_GetsTheSameBytes()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        Exported: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, NoPicture, false);
        Row.Pic.ImportStream(InS, 'd', 'text/plain');
        Row.Pic2.ImportStream(InS, 'd2', 'text/plain');
        Exported.CreateOutStream(OutS);
        Row.Pic2.ExportStream(OutS);
        Assert.AreEqual(19, Exported.Length(), 'bytes of the second import');
        AssertNotMoved(InS, 1, 104, 'after two imports');
    end;

    // Expect: image/jpeg, a Word type, application/octet-stream and application/pdf leave the position where it was.
    [Test]
    procedure ImportStream_Success_OtherMimeTypes_KeepPosition()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, Png, true);
        Id := Row.Pic.ImportStream(InS, 'd', 'image/jpeg');
        Assert.IsFalse(IsNullGuid(Id), 'image/jpeg: imported');
        AssertNotMoved(InS, 4, 137, 'image/jpeg');

        StreamOf(TempBlob, InS, NoPicture, true);
        Id := Row.Pic2.ImportStream(InS, 'd', 'application/octet-stream');
        Assert.IsFalse(IsNullGuid(Id), 'octet-stream: imported');
        AssertNotMoved(InS, 4, 104, 'octet-stream');

        StreamOf(TempBlob, InS, NoPicture, true);
        Id := Row.Pic2.ImportStream(InS, 'd', 'application/pdf');
        Assert.IsFalse(IsNullGuid(Id), 'pdf: imported');
        AssertNotMoved(InS, 4, 104, 'pdf');

        NewRow(Row);
        StreamOf(TempBlob, InS, NoPicture, true);
        Id := Row.Pic.ImportStream(InS, 'd', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document');
        Assert.IsTrue(IsNullGuid(Id), 'word, no package: no media');
        AssertNotMoved(InS, 4, 104, 'word');
    end;

    // Expect: the 4-argument form imports a picture and leaves the position where it was, for any file name.
    [Test]
    procedure ImportStream_FourArguments_Success_KeepsPosition()
    var
        Row: Record "LT MSP Row";
    begin
        NewRow(Row);
        FourArgumentsImports(Png, 137, 'image/png', 'a.png');
        FourArgumentsImports(Png, 137, 'image/png', 'a.txt');
        FourArgumentsImports(Png, 137, 'image/png', '');
        FourArgumentsImports(Png, 137, 'image/png', 'a');
        FourArgumentsImports(Png, 137, 'image/png', 'a.jpg');
        FourArgumentsImports(Png, 137, 'image/png', 'C:\dir\a.png');
        FourArgumentsImports(NoPicture, 104, 'application/octet-stream', 'a.png');
        FourArgumentsImports(NoPicture, 104, 'text/plain', 'a.png');
    end;

    // Expect: without a MIME type, bytes that are no picture import under a name that is no picture name.
    [Test]
    procedure ImportStream_NoMimeType_NoPictureName_Imports()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        FourArgumentsImports(NoPicture, 104, '', 'a.txt');
        FourArgumentsImports(NoPicture, 104, '', '');
        FourArgumentsImports(NoPicture, 104, '', 'a.svg');
        FourArgumentsImports(NoPicture, 104, '', 'a.pdf');
        FourArgumentsImports(NoPicture, 104, '', 'png');
        FourArgumentsImports(NoPicture, 104, '', 'a.png.txt');
        FourArgumentsImports(NoPicture, 104, '', 'a.png ');
        StreamOf(TempBlob, InS, NoPicture, true);
        Id := Row.Pic.ImportStream(InS, 'd', '');
        Assert.IsFalse(IsNullGuid(Id), '3 arguments, empty MIME type: imported');
        AssertNotMoved(InS, 4, 104, '3 arguments, empty MIME type');
    end;

    // Expect: an InStream of a resource keeps the position.
    [Test]
    procedure ImportStream_Success_ResourceSource_KeepsPosition()
    var
        Row: Record "LT MSP Row";
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        NavApp.GetResource('msp/pixel.bin', InS);
        Id := Row.Pic.ImportStream(InS, 'd', 'image/png');
        Assert.IsFalse(IsNullGuid(Id), 'resource: imported');
        AssertNotMoved(InS, 1, 137, 'resource');
    end;

    // Expect: an InStream over what Report.SaveAs Xml wrote keeps the position.
    [Test]
    procedure ImportStream_Success_ReportXmlSource_KeepsPosition()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        TempBlob.CreateOutStream(OutS);
        Report.SaveAs(Report::"LT MSP Report", '', ReportFormat::Xml, OutS);
        TempBlob.CreateInStream(InS);
        Id := Row.Pic.ImportStream(InS, 'd', 'text/plain');
        Assert.IsFalse(IsNullGuid(Id), 'report Xml: imported');
        AssertNotMoved(InS, 1, 239, 'report Xml');
    end;

    // Expect: the import of what Report.SaveAs Pdf wrote into a Blob field leaves the position at 1; CopyStream then copies
    // the whole output.
    [Test]
    procedure ImportStream_Success_ReportPdfSource_CopiesEverything()
    begin
        ReportOutputKeptAfterImport(Report::"LT MSP Word Report", ReportFormat::Pdf, 0, false);
    end;

    // Expect: the same for a partly read Pdf output imported into a MediaSet: CopyStream copies the rest.
    [Test]
    procedure ImportStream_Success_ReportPdfPartlyRead_MediaSet_CopiesTheRest()
    begin
        ReportOutputKeptAfterImport(Report::"LT MSP Word Report", ReportFormat::Pdf, 4, true);
    end;

    // Expect: the same for a Word output imported into a Media.
    [Test]
    procedure ImportStream_Success_ReportWordSource_CopiesEverything()
    begin
        ReportOutputKeptAfterImport(Report::"LT MSP Word Report", ReportFormat::Word, 0, false);
    end;

    // Expect: the same for a partly read Xml output imported into a MediaSet.
    [Test]
    procedure ImportStream_Success_ReportXmlPartlyRead_MediaSet_CopiesTheRest()
    begin
        ReportOutputKeptAfterImport(Report::"LT MSP Report", ReportFormat::Xml, 4, true);
    end;

    local procedure ReportOutputKeptAfterImport(ReportId: Integer; Format: ReportFormat; Skip: Integer; IntoMediaSet: Boolean)
    var
        Row: Record "LT MSP Row";
        Target: Record "LT MSP Row" temporary;
        InS: InStream;
        OutS: OutStream;
        B: Byte;
        Length: Integer;
        I: Integer;
    begin
        NewRow(Row);
        Row.Src.CreateOutStream(OutS);
        Report.SaveAs(ReportId, '', Format, OutS);
        Row.Src.CreateInStream(InS);
        for I := 1 to Skip do
            InS.Read(B);
        Length := InS.Length;
        if IntoMediaSet then
            Assert.IsFalse(IsNullGuid(Row.Pics.ImportStream(InS, '')), 'imported')
        else
            Assert.IsFalse(IsNullGuid(Row.Pic.ImportStream(InS, '')), 'imported');
        Assert.AreEqual(Skip + 1, InS.Position, 'position');
        Assert.IsFalse(InS.EOS, 'EOS');
        Target.Src.CreateOutStream(OutS);
        CopyStream(OutS, InS);
        Assert.IsTrue(Target.Src.HasValue, 'copy has a value');
        Assert.AreEqual(Length - Skip, Target.Src.Length, 'bytes copied');
    end;

    local procedure FourArgumentsImports(Payload: Text; FirstByte: Integer; Mime: Text; FileName: Text)
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, Payload, true);
        Id := Row.Pic.ImportStream(InS, 'd', Mime, FileName);
        Assert.IsFalse(IsNullGuid(Id), StrSubstNo('%1 %2: imported', Mime, FileName));
        AssertNotMoved(InS, 4, FirstByte, StrSubstNo('%1 %2', Mime, FileName));
    end;

#if not BC29PLUS
    // Expect: a failed import with a used result gives the null id and leaves the position where it was.
    [Test]
    procedure ImportStream_Failed_UsedResult_KeepsPosition()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, NoPicture, false);
        Id := Row.Pic.ImportStream(InS, 'd', 'image/png');
        Assert.IsTrue(IsNullGuid(Id), 'media: failed');
        AssertNotMoved(InS, 1, 104, 'media');

        StreamOf(TempBlob, InS, NoPicture, true);
        Id := Row.Pics.ImportStream(InS, 'd', 'image/png');
        Assert.IsTrue(IsNullGuid(Id), 'set: failed');
        AssertNotMoved(InS, 4, 104, 'set');
    end;

    // Expect: after asserterror on a failed import the position is where it was, and a text/plain import then gets all 19 bytes.
    [Test]
    procedure ImportStream_Failed_AssertError_KeepsPosition()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        Exported: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, NoPicture, true);
        asserterror Row.Pic.ImportStream(InS, 'd', 'image/png');
        Assert.AreEqual('ImageLoadError:Argument', GetLastErrorCode(), 'error code');
        Assert.AreEqual(4, InS.Position, 'position after asserterror');
        Row.Pic2.ImportStream(InS, 'd2', 'text/plain');
        Exported.CreateOutStream(OutS);
        Row.Pic2.ExportStream(OutS);
        Assert.AreEqual(19, Exported.Length(), 'bytes of the next import');
        AssertNotMoved(InS, 4, 104, 'after both imports');
    end;

    // Expect: the 4-argument form checks the bytes under a picture MIME type, whatever the file name.
    [Test]
    procedure ImportStream_FourArguments_Failed_KeepsPosition()
    begin
        FourArgumentsFails('image/png', 'a.png');
        FourArgumentsFails('image/png', 'a.txt');
        FourArgumentsFails('image/png', '');
        FourArgumentsFails('image/png', 'a');
        FourArgumentsFails('image/png', 'a.jpg');
        FourArgumentsFails('image/png', 'C:\dir\a.png');
        FourArgumentsFails('image/jpeg', 'a.png');
        FourArgumentsFails('IMAGE/PNG', 'a.png');
    end;

    // Expect: without a MIME type a picture file name alone makes the bytes be checked.
    [Test]
    procedure ImportStream_NoMimeType_PictureName_Fails()
    begin
        FourArgumentsFails('', 'a.png');
        FourArgumentsFails('', 'b.png');
        FourArgumentsFails('', 'x.PNG');
        FourArgumentsFails('', 'a.jpg');
        FourArgumentsFails('', 'a.JPG');
        FourArgumentsFails('', 'a.jpeg');
        FourArgumentsFails('', 'a.jpe');
        FourArgumentsFails('', 'a.jfif');
        FourArgumentsFails('', 'a.gif');
        FourArgumentsFails('', 'a.bmp');
        FourArgumentsFails('', 'a.dib');
        FourArgumentsFails('', 'a.tif');
        FourArgumentsFails('', 'a.tiff');
        FourArgumentsFails('', 'a.webp');
        FourArgumentsFails('', 'a.ico');
        FourArgumentsFails('', 'a.emf');
        FourArgumentsFails('', 'a.wmf');
        FourArgumentsFails('', '.png');
        FourArgumentsFails('', 'a.txt.png');
        FourArgumentsFails('', 'C:\dir\a.png');
        FourArgumentsFails('', 'C:/dir/a.png');
    end;

    // Expect: the statement form of the 4-argument import raises and leaves the position where it was.
    [Test]
    procedure ImportStream_FourArguments_Failed_Statement_Raises()
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, NoPicture, false);
        asserterror Row.Pic.ImportStream(InS, 'd', 'image/png', 'a.png');
        Assert.AreEqual('ImageLoadError:Argument', GetLastErrorCode(), 'error code');
        AssertNotMoved(InS, 1, 104, 'statement');
    end;

    // Expect: a failed import of a resource leaves the position where it was.
    [Test]
    procedure ImportStream_Failed_ResourceSource_KeepsPosition()
    var
        Row: Record "LT MSP Row";
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        NavApp.GetResource('msp/nopicture.bin', InS);
        Id := Row.Pic.ImportStream(InS, 'd', 'image/png');
        Assert.IsTrue(IsNullGuid(Id), 'resource: failed');
        AssertNotMoved(InS, 1, 104, 'resource');
    end;

    local procedure FourArgumentsFails(Mime: Text; FileName: Text)
    var
        Row: Record "LT MSP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Id: Guid;
    begin
        NewRow(Row);
        StreamOf(TempBlob, InS, NoPicture, true);
        Id := Row.Pic.ImportStream(InS, 'd', Mime, FileName);
        Assert.IsTrue(IsNullGuid(Id), StrSubstNo('%1 %2: failed', Mime, FileName));
        AssertNotMoved(InS, 4, 104, StrSubstNo('%1 %2', Mime, FileName));
    end;
#endif
}
