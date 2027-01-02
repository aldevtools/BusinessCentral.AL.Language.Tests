// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-importstream-method
// Scope: in-scope
// Fixtures used: self-contained table 77654, reports 77656 and 77657 (layout reports/LtSrsWord.docx), codeunit 77655,
//        resources session/res/msp/
// Probe: aldevtools/BusinessCentral.AL.Runner#10777. Continues MediaImportMimeSignatures.al: where the InStream stands after
//        Media.ImportStream and MediaSet.ImportStream.
// The 4-argument form: tests/al-language-onprem, MediaImportStreamPositionFour.al.
// Facts (BC 27.5, 28.5): the import never moves the InStream. Position and EOS are the same after it. The next read gets the byte at
//        that position. Cells:
//        - Successful imports from a Temp Blob: Media, 3 arguments, image/png, used result and statement form, unread and partly
//          read; partly read only: MediaSet with 2 and 3 arguments, Media with 2 arguments, and a text/plain import into a Media.
//        - A Blob field and an HttpContent: only a successful, unread, 3-argument image/png import into a Media.
//        - Failed imports from a Temp Blob, 3 arguments, image/png: used result for an unread Media and a partly read MediaSet;
//          asserterror for a partly read Media only, after which a text/plain import of the same stream gets all its bytes.
//        - A second import of the same InStream stores the same number of bytes (19) as the first one had to read.
//        The same holds for the 4-argument form, for image/jpeg, a Word type, application/octet-stream and application/pdf, and for
//        a resource and a Report.SaveAs Xml source (a File source: tests/al-language-onprem, MediaImportStreamPositionFile.al). The
//        4-argument form checks the bytes under a picture MIME type; with an empty MIME type a picture file name extension makes it
//        check them.
//        It also holds for an InStream over a Report.SaveAs Pdf or Word output, imported with the 2-argument form (no MIME type),
//        and for a partly read Xml output imported into a MediaSet: CopyStream afterwards copies everything from the position on.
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

    // Expect: a second import of the same InStream stores 19 bytes, as many as the first one had to read.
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
#endif
}
