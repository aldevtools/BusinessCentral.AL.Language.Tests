// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-generate-pdf-attachments
// Scope: in-scope (Cloud-compatible)
// Fixtures used: PATFixtures.al (97140..97142), ALT Fixture Cleanup
// BC versions: 27.5+
// Probe (al-runner issue 12551): files that OnPreRendering adds to the RenderingPayload of a PDF, read back with "PDF Document".
// Measured on a local BC 28.5; the corpus CI runs the other versions.
// Cells: number of files, listing order, trigger route (report, report extension, both), call form, repeated and nested runs,
// relationship, description, MIME type, primary document and save format, and the payloads BC refuses.
// Also a second save into a Blob that is not emptied: a shorter file, and a refused save. All other tests empty the Blob first.
// Not measured: a protected PDF, additionalDocuments, a Word layout, a layout-less report, SaveAs to a file, a request page save.
codeunit 97143 "PAT Pdf Attachment Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit "Assert";
        State: Codeunit "PAT State";
        Payload: Codeunit "PAT Payload";
        Reader: Codeunit "PAT Reader";
        NoneLbl: Label 'save=ok|count=0|names=|found=false|len=0', Locked = true;
        MultipleLbl: Label '|stream=ERR{A call to Microsoft.BusinessCentral.DocumentProcessor.PdfAttachmentManager.GetInvoiceAttachment failed with this message: Multiple selectable attachments found in the PDF file.}', Locked = true;
        NotFoundLbl: Label '|found=false|len=0', Locked = true;
        InvoiceNameLbl: Label 'save=ERR{An electronic invoice requires exactly one invoice attachment named ''factur-x.xml'' or ''xrechnung.xml''. The primary document must match this attachment.}code=ReportSaveAs|hasvalue=false', Locked = true;
        InvoiceMimeLbl: Label 'save=ERR{The invoice attachment must use the MIME type ''text/xml'' or ''application/xml''.}code=ReportSaveAs|hasvalue=false', Locked = true;
        UniqueLbl: Label 'save=ERR{Embedded documents must use unique names. Document %1 already exist in the collection}code=ReportSaveAs|hasvalue=false', Locked = true;
        DeserializeLbl: Label 'save=ERR{Unable to deserialize report rendering payload.}code=ReportRendering:Json|hasvalue=false', Locked = true;

    // ── number of files and trigger route ────────────────────────────────

    [Test]
    procedure Report_SaveAsPdf_OwnTriggerNoFile_HasNoAttachment()
    begin
        CheckOwn('NONE', NoneLbl);
        Assert.AreEqual('pre(NONE,none);post;', State.GetLog(), 'OnPreRendering runs once, before OnPostReport');
    end;

    [Test]
    procedure Report_SaveAsPdf_OwnTriggerOneFile_ReadsBack()
    begin
        CheckOwn('ONE', Single('factur-x.xml'));
        Assert.AreEqual('pre(ONE,none);post;', State.GetLog(), 'trigger order');
    end;

    [Test]
    procedure Report_SaveAsPdf_OwnTriggerOneDataFile_IsReturnedAsInvoice()
    begin
        CheckOwn('ONEDATA', Single('data.xml'));
    end;

    [Test]
    procedure Report_SaveAsPdf_OwnTriggerThreeFiles_ListsThemAndReturnsThePrimary()
    begin
        CheckOwn('THREE', Three());
    end;

    [Test]
    procedure ReportInstance_SaveAsPdf_OwnTriggerThreeFiles_SameResult()
    begin
        Run(Report::"PAT Own Trigger", 'THREE', '', true, Three());
    end;

    [Test]
    procedure Report_SaveAsPdf_ExtensionTriggerNoFile_HasNoAttachment()
    begin
        Run(Report::"PAT Plain", '', 'NONE', false, NoneLbl);
        Assert.AreEqual('pre(NONE,none);', State.GetLog(), 'trigger runs');
    end;

    [Test]
    procedure Report_SaveAsPdf_ExtensionTriggerOneFile_ReadsBack()
    begin
        Run(Report::"PAT Plain", '', 'ONE', false, Single('factur-x.xml'));
    end;

    [Test]
    procedure ReportInstance_SaveAsPdf_ExtensionTriggerOneFile_ReadsBack()
    begin
        Run(Report::"PAT Plain", '', 'ONE', true, Single('factur-x.xml'));
    end;

    [Test]
    procedure Report_SaveAsPdf_ExtensionTriggerThreeFiles_ListsThemAndReturnsThePrimary()
    begin
        Run(Report::"PAT Plain", '', 'THREE', false, Three());
    end;

    [Test]
    procedure Report_SaveAsPdf_BothTriggersNoFile_HasNoAttachment()
    begin
        Run(Report::"PAT Both", 'NONE', 'NONE', false, NoneLbl);
        Assert.AreEqual('own;pre(NONE,none);ext;pre(NONE,none);', State.GetLog(), 'report first, then extension');
    end;

    [Test]
    procedure Report_SaveAsPdf_BothTriggersOneFileEach_KeepsBoth()
    begin
        Run(Report::"PAT Both", 'ALPHA', 'ZULU', false, 'save=ok|count=2|names=[alpha.txt][zulu.txt]' + MultipleLbl);
        Assert.AreEqual('own;pre(ALPHA,none);ext;pre(ZULU,n1);', State.GetLog(), 'the extension sees the report''s file');
    end;

    [Test]
    procedure ReportInstance_SaveAsPdf_BothTriggersOneFileEach_ListsByName()
    begin
        Run(Report::"PAT Both", 'ZULU', 'ALPHA', true, 'save=ok|count=2|names=[alpha.txt][zulu.txt]' + MultipleLbl);
        Assert.AreEqual('own;pre(ZULU,none);ext;pre(ALPHA,n1);', State.GetLog(), 'trigger order');
    end;

    [Test]
    procedure Report_SaveAsPdf_BothTriggersOnlyReportAddsAFile_ReadsBack()
    begin
        Run(Report::"PAT Both", 'ONE', 'NONE', false, Single('factur-x.xml'));
        Assert.AreEqual('own;pre(ONE,none);ext;pre(NONE,n1);', State.GetLog(), 'the extension sees the report''s file');
    end;

    [Test]
    procedure Report_SaveAsPdf_BothTriggersOnlyExtensionAddsAFile_ReadsBack()
    begin
        Run(Report::"PAT Both", 'NONE', 'ONE', false, Single('factur-x.xml'));
    end;

    [Test]
    procedure Report_SaveAsPdf_BothTriggersSameName_IsRefused()
    begin
        Run(Report::"PAT Both", 'ALPHA', 'ALPHA', false, StrSubstNo(UniqueLbl, 'alpha.txt'));
    end;

    [Test]
    procedure PdfDocument_ToJson_SecondPrimaryDocument_Throws()
    begin
        Run(Report::"PAT Both", 'PRIMA', 'PRIMB', false,
            'save=ERR{The rendering payload already contains a primary document. This cannot be overwritten.}code=Dialog|hasvalue=false');
    end;

    // ── listing order and names ──────────────────────────────────────────

    [Test]
    procedure PdfDocument_GetAttachmentNames_ManyFiles_AreOrderedByName()
    begin
        CheckOwn('ORDER', 'save=ok|count=11|names=[_z.xml][10.xml][9.xml][a b.xml][a_.xml][a-b.xml][a.xml][a2.xml][b.xml][B2.xml][C.xml]' + MultipleLbl);
    end;

    [Test]
    procedure PdfDocument_GetAttachmentNames_NonAsciiNames_AreOrderedByLetter()
    begin
        CheckOwn('NONASCII2', 'save=ok|count=3|names=[a.xml][ä.xml][z.xml]' + MultipleLbl);
    end;

    [Test]
    procedure PdfDocument_GetAttachmentNames_NonAsciiName_IsKept()
    begin
        CheckOwn('NONASCII', Single('Rechnung-ä€ж.xml'));
    end;

    [Test]
    procedure Report_SaveAsPdf_NamesDifferingInCase_AreBothKept()
    begin
        CheckOwn('DUPCASE', 'save=ok|count=2|names=[twice.xml][TWICE.xml]' + MultipleLbl);
    end;

    [Test]
    procedure Report_SaveAsPdf_NamesDifferingInCaseAddedInReverse_ListTheSame()
    begin
        CheckOwn('REVCASE', 'save=ok|count=2|names=[twice.xml][TWICE.xml]' + MultipleLbl);
    end;

    [Test]
    procedure Report_SaveAsPdf_EmptyName_IsNamedAfterTheTemporaryFile()
    var
        Result: Text;
    begin
        Initialize();
        State.SetOwn('EMPTYNAME');
        Result := Reader.Observe(Report::"PAT Own Trigger", false);
        Assert.IsTrue(Result.StartsWith('save=ok|count=1|names=['), Result);
        Assert.IsTrue(Result.EndsWith('.tmp]|found=true|len=38|content=' + Payload.Content('factur-x.xml')), Result);
    end;

    // ── repeated and nested runs ─────────────────────────────────────────

    [Test]
    procedure Report_SaveAsPdf_SecondRunWithoutFiles_HasNoLeftover()
    begin
        CheckOwn('THREE', Three());
        State.SetOwn('NONE');
        Assert.AreEqual(NoneLbl, Reader.Observe(Report::"PAT Own Trigger", false), 'second run');
    end;

    [Test]
    procedure ReportInstance_SaveAsPdf_AfterClear_HasOnlyTheNewFile()
    var
        Rep: Report "PAT Own Trigger";
        Pdf: Codeunit "PDF Document";
        First: Codeunit "Temp Blob";
        Second: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
        Names: List of [Text];
    begin
        Initialize();
        State.SetOwn('ALPHA');
        First.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Pdf, OutStr);
        Clear(Rep);
        State.SetOwn('ZULU');
        Second.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Pdf, OutStr);
        First.CreateInStream(InStr);
        Names := Pdf.GetAttachmentNames(InStr);
        Assert.AreEqual(1, Names.Count(), 'first run count');
        Assert.AreEqual('alpha.txt', Names.Get(1), 'first run name');
        Second.CreateInStream(InStr);
        Names := Pdf.GetAttachmentNames(InStr);
        Assert.AreEqual(1, Names.Count(), 'second run count');
        Assert.AreEqual('zulu.txt', Names.Get(1), 'second run name');
    end;

    [Test]
    procedure Report_SaveAsPdf_RunInsideOnPostReport_KeepsItsOwnFiles()
    begin
        CheckNested('ZULU', 'save=ok|count=1|names=[zulu.txt]|found=true|len=34|content=' + Payload.Content('zulu.txt'));
    end;

    [Test]
    procedure Report_SaveAsPdf_RunWithoutFilesInsideOnPostReport_DoesNotTakeTheOuterFiles()
    begin
        CheckNested('NONE', NoneLbl);
    end;

    // ── relationship, description, MIME type: the PDF objects ────────────

    [Test]
    procedure Report_SaveAsPdf_FiveRelationships_AreWrittenToTheFileSpecifications()
    begin
        CheckOwn('REL', 'save=ok|count=5|names=[rel0.xml][rel1.xml][rel2.xml][rel3.xml][rel4.xml]' + MultipleLbl);
        // AL Data (0) is written as Source and AL Source (1) as Data.
        Assert.AreEqual(
            'specs=[desc=desc of rel0.xml rel=Source][desc=desc of rel1.xml rel=Data][desc=desc of rel2.xml rel=Alternative]' +
            '[desc=desc of rel3.xml rel=Supplement][desc=desc of rel4.xml rel=Unspecified] types=[/Subtype/text#2Fxml][/Subtype/text#2Fxml]' +
            '[/Subtype/text#2Fxml][/Subtype/text#2Fxml][/Subtype/text#2Fxml] xmp= catalogAF=false',
            Reader.PdfFacts(), 'PDF objects');
    end;

    [Test]
    procedure Report_SaveAsPdf_NoRelationshipInPayload_WritesSource()
    begin
        CheckFacts('NOREL', 'desc of factur-x.xml', 'Source', '/Subtype/text#2Fxml');
    end;

    [Test]
    procedure Report_SaveAsPdf_RelationshipFour_WritesUnspecified()
    begin
        CheckFacts('REL4', 'desc of factur-x.xml', 'Unspecified', '/Subtype/text#2Fxml');
    end;

    [Test]
    procedure Report_SaveAsPdf_RelationshipNine_WritesUnspecified()
    begin
        CheckFacts('REL9', 'desc of factur-x.xml', 'Unspecified', '/Subtype/text#2Fxml');
    end;

    [Test]
    procedure Report_SaveAsPdf_RelationshipMinusOne_WritesUnspecified()
    begin
        CheckFacts('RELM1', 'desc of factur-x.xml', 'Unspecified', '/Subtype/text#2Fxml');
    end;

    [Test]
    procedure Report_SaveAsPdf_RelationshipByName_IsAccepted()
    begin
        CheckFacts('RELNAME', 'desc of factur-x.xml', 'Alternative', '/Subtype/text#2Fxml');
    end;

    [Test]
    procedure Report_SaveAsPdf_RelationshipUnknownText_IsRefused()
    begin
        CheckOwn('RELTEXT', DeserializeLbl);
    end;

    [Test]
    procedure Report_SaveAsPdf_RelationshipEmptyText_IsRefused()
    begin
        CheckOwn('RELEMPTY', DeserializeLbl);
    end;

    [Test]
    procedure Report_SaveAsPdf_NoDescription_WritesAnEmptyOne()
    begin
        CheckFacts('NODESC', '', 'Source', '/Subtype/text#2Fxml');
    end;

    [Test]
    procedure Report_SaveAsPdf_UnknownMimeType_IsKeptAndNotAnInvoice()
    begin
        CheckOwn('MIME:nonsense', Listed('factur-x.xml') + NotFoundLbl);
        Assert.AreEqual('specs=[desc=desc of factur-x.xml rel=Source] types=[/Subtype/nonsense] xmp= catalogAF=false', Reader.PdfFacts(), 'PDF objects');
    end;

    [Test]
    procedure Report_SaveAsPdf_EmptyMimeType_IsNotAnInvoice()
    begin
        CheckOwn('MIME:', Listed('factur-x.xml') + NotFoundLbl);
    end;

    [Test]
    procedure PdfDocument_GetDocumentAttachmentStream_NoMimeType_Throws()
    begin
        CheckOwn('NOMIME', Listed('factur-x.xml') +
            '|stream=ERR{A call to Microsoft.BusinessCentral.DocumentProcessor.PdfAttachmentManager.GetInvoiceAttachment failed with this message: Object reference not set to an instance of an object.}');
    end;

    [Test]
    procedure PdfDocument_GetDocumentAttachmentStream_ApplicationXml_IsAnInvoice()
    begin
        CheckOwn('MIME:application/xml', Single('factur-x.xml'));
    end;

    [Test]
    procedure PdfDocument_GetDocumentAttachmentStream_UpperCaseTextXml_IsAnInvoice()
    begin
        CheckOwn('MIME:TEXT/XML', Single('factur-x.xml'));
    end;

    [Test]
    procedure PdfDocument_GetDocumentAttachmentStream_TextPlain_IsNotAnInvoice()
    begin
        CheckOwn('MIME:text/plain', Listed('factur-x.xml') + NotFoundLbl);
    end;

    [Test]
    procedure PdfDocument_GetDocumentAttachmentStream_ApplicationPdf_IsNotAnInvoice()
    begin
        CheckOwn('MIME:application/pdf', Listed('factur-x.xml') + NotFoundLbl);
    end;

    [Test]
    procedure PdfDocument_GetDocumentAttachmentStream_ImagePng_IsNotAnInvoice()
    begin
        CheckOwn('MIME:image/png', Listed('factur-x.xml') + NotFoundLbl);
    end;

    [Test]
    procedure PdfDocument_GetDocumentAttachmentStream_PlusXmlSuffix_IsNotAnInvoice()
    begin
        CheckOwn('MIME:application/foo+xml', Listed('factur-x.xml') + NotFoundLbl);
    end;

    [Test]
    procedure PdfDocument_GetDocumentAttachmentStream_XmlBeforePlain_ReturnsTheXml()
    begin
        CheckOwn('TWO:text/xml,text/plain', Pair('first.bin'));
    end;

    [Test]
    procedure PdfDocument_GetDocumentAttachmentStream_PlainBeforeXml_ReturnsTheXml()
    begin
        CheckOwn('TWO:text/plain,text/xml', Pair('second.bin'));
    end;

    [Test]
    procedure PdfDocument_GetDocumentAttachmentStream_TextXmlAndApplicationXml_ReturnsTheFirst()
    begin
        CheckOwn('TWO:text/xml,application/xml', Pair('first.bin'));
    end;

    [Test]
    procedure PdfDocument_GetDocumentAttachmentStream_TwoPlainFiles_FindsNone()
    begin
        CheckOwn('TWO:text/plain,text/plain', 'save=ok|count=2|names=[first.bin][second.bin]' + NotFoundLbl);
    end;

    // ── invoice attachments without a primary document ───────────────────

    [Test]
    procedure PdfDocument_GetDocumentAttachmentStream_InvoiceNameAndOtherWithoutPrimary_Throws()
    begin
        CheckOwn('TWONOPRIM', 'save=ok|count=2|names=[other.txt][xrechnung.xml]' + MultipleLbl);
    end;

    [Test]
    procedure PdfDocument_GetDocumentAttachmentStream_TwoInvoiceNamesWithoutPrimary_Throws()
    begin
        CheckOwn('TWOINVNOPRIM', 'save=ok|count=2|names=[factur-x.xml][xrechnung.xml]' + MultipleLbl);
    end;

    [Test]
    procedure PdfDocument_GetDocumentAttachmentStream_ZugferdNameWithoutPrimary_ReadsBack()
    begin
        CheckOwn('ZUGNOPRIM', Single('zugferd-invoice.xml'));
    end;

    // ── primary document and save format ─────────────────────────────────

    [Test]
    procedure Report_SaveAsPdf_PrimaryDocument_WritesTheInvoiceMetadata()
    begin
        CheckOwn('ONE', Single('factur-x.xml'));
        Assert.AreEqual(
            'specs=[desc=desc of factur-x.xml rel=Alternative] types=[/Subtype/text#2Fxml] xmp=[part=3][conformance=B][file=factur-x.xml][level=EXTENDED] catalogAF=true',
            Reader.PdfFacts(), 'PDF objects');
    end;

    [Test]
    procedure Report_SaveAsPdf_PrimaryXrechnung_WritesTheXrechnungLevel()
    var
        Facts: Text;
    begin
        CheckOwn('THREE', Three());
        Facts := Reader.PdfFacts();
        Assert.IsTrue(Facts.EndsWith('xmp=[part=3][conformance=B][file=xrechnung.xml][level=XRECHNUNG] catalogAF=true'), Facts);
    end;

    [Test]
    procedure Report_SaveAsPdf_PrimaryOtherName_IsRefused()
    begin
        CheckOwn('PRIMOTHER', InvoiceNameLbl);
    end;

    [Test]
    procedure Report_SaveAsPdf_PrimaryOtherNameFromExtension_IsRefused()
    begin
        Run(Report::"PAT Plain", '', 'PRIMOTHER', false, InvoiceNameLbl);
    end;

    [Test]
    procedure Report_SaveAsPdf_PrimaryZugferdName_IsRefused()
    begin
        CheckOwn('PRIMZUG', InvoiceNameLbl);
    end;

    [Test]
    procedure Report_SaveAsPdf_PrimaryNameInOtherCase_IsRefused()
    begin
        CheckOwn('PRIMCASE', InvoiceNameLbl);
    end;

    [Test]
    procedure Report_SaveAsPdf_BothInvoiceNames_IsRefused()
    begin
        CheckOwn('TWOINV', InvoiceNameLbl);
    end;

    [Test]
    procedure Report_SaveAsPdf_PrimaryDocumentWithTextPlain_IsRefused()
    begin
        CheckOwn('PMIME:text/plain', InvoiceMimeLbl);
    end;

    [Test]
    procedure Report_SaveAsPdf_PrimaryDocumentWithEmptyMimeType_IsRefused()
    begin
        CheckOwn('PMIME:', InvoiceMimeLbl);
    end;

    [Test]
    procedure Report_SaveAsPdf_EinvoiceWithoutPrimaryWithInvoiceName_IsAccepted()
    begin
        CheckOwn('EINVNOPRIM', Single('factur-x.xml'));
        Assert.AreEqual(
            'specs=[desc=desc of factur-x.xml rel=Source] types=[/Subtype/text#2Fxml] xmp=[part=3][conformance=B][file=factur-x.xml][level=EXTENDED] catalogAF=true',
            Reader.PdfFacts(), 'PDF objects');
    end;

    [Test]
    procedure Report_SaveAsPdf_EinvoiceWithoutPrimaryWithOtherName_IsRefused()
    begin
        CheckOwn('EINVNOPRIMOTHER', InvoiceNameLbl);
    end;

    [Test]
    procedure Report_SaveAsPdf_EinvoicePrimaryNamesAMissingAttachment_IsRefused()
    begin
        CheckOwn('EINVPRIMABSENT', InvoiceNameLbl);
    end;

    [Test]
    procedure Report_SaveAsPdf_EinvoicePrimaryDiffersFromTheAttachment_IsRefused()
    begin
        CheckOwn('EINVPRIMDIFF', InvoiceNameLbl);
    end;

    [Test]
    procedure Report_SaveAsPdf_EinvoiceWithEmptyAttachmentList_IsAccepted()
    begin
        CheckOwn('EINVEMPTY', NoneLbl);
    end;

    [Test]
    procedure Report_SaveAsPdf_EmptyAttachmentList_IsAccepted()
    begin
        CheckOwn('EMPTYARR', NoneLbl);
    end;

    [Test]
    procedure Report_SaveAsPdf_PrimaryDocumentWithoutSaveFormat_WritesNoInvoiceMetadata()
    begin
        CheckOwn('PRIMNOFMT', Single('factur-x.xml'));
        CheckPlainFacts();
    end;

    [Test]
    procedure Report_SaveAsPdf_OtherPrimaryWithoutSaveFormat_IsAccepted()
    begin
        CheckOwn('PRIMNOFMTOTHER',
            'save=ok|count=1|names=[other.xml]|found=true|len=38|content=' + Payload.Content('factur-x.xml'));
    end;

    [Test]
    procedure Report_SaveAsPdf_SaveFormatPdfA_WritesThePdfAEntries()
    begin
        CheckOwn('PDFA', Single('factur-x.xml'));
        Assert.AreEqual(
            'specs=[desc=desc of factur-x.xml rel=Source] types=[/Subtype/text#2Fxml] xmp=[part=3][conformance=B] catalogAF=true',
            Reader.PdfFacts(), 'PDF objects');
    end;

    [Test]
    procedure Report_SaveAsPdf_UnknownSaveFormat_IsIgnored()
    begin
        CheckOwn('FMT9', Single('factur-x.xml'));
        CheckPlainFacts();
    end;

    // ── other refusals ───────────────────────────────────────────────────

    [Test]
    procedure PdfDocument_AddAttachment_SameNameTwice_Throws()
    begin
        CheckOwn('DUPAL', 'save=ERR{Attachment with name twice.xml already exists.}code=Dialog|hasvalue=false');
    end;

    [Test]
    procedure Report_SaveAsPdf_SameNameTwiceInPayload_IsRefused()
    begin
        CheckOwn('DUPRAW', StrSubstNo(UniqueLbl, 'factur-x.xml'));
    end;

    [Test]
    procedure Report_SaveAsPdf_MissingFile_IsRefused()
    begin
        CheckOwn('MISSFILE', 'save=ERR{Could not find a part of the path ''C:\no-such-folder\no-such-file.xml''.}code=ReportSaveAs|hasvalue=false');
    end;

    [Test]
    procedure Report_SaveAsPdf_MissingFileFromExtension_IsRefused()
    begin
        Run(Report::"PAT Plain", '', 'MISSFILE', false,
            'save=ERR{Could not find a part of the path ''C:\no-such-folder\no-such-file.xml''.}code=ReportSaveAs|hasvalue=false');
    end;

    [Test]
    procedure Report_SaveAsPdf_EmptyFileName_IsRefused()
    begin
        CheckOwn('EMPTYFILE', 'save=ERR{The value cannot be an empty string. (Parameter ''path'')}code=ReportSaveAs|hasvalue=false');
    end;

    [Test]
    procedure Report_SaveAsPdf_NoFileName_IsRefused()
    begin
        CheckOwn('NOFILE', 'save=ERR{Value cannot be null. (Parameter ''path'')}code=ReportSaveAs|hasvalue=false');
    end;

    [Test]
    procedure Report_SaveAsPdf_NoName_IsRefused()
    begin
        CheckOwn('NONAME', 'save=ERR{Object reference not set to an instance of an object.}code=ReportSaveAs|hasvalue=false');
    end;

    // ── a second save into the same Blob ─────────────────────────────────

    [Test]
    procedure Report_SaveAsPdf_OverALongerBlob_KeepsTheEarlierBytesAfterTheNewFile()
    var
        Length: Integer;
    begin
        CheckOwn('REL', 'save=ok|count=5|names=[rel0.xml][rel1.xml][rel2.xml][rel3.xml][rel4.xml]' + MultipleLbl);
        Length := Reader.BlobLength();

        State.Reset();
        State.SetOwn('NONE');
        Assert.AreEqual(NoneLbl, Reader.ObserveOverEarlierContent(Report::"PAT Own Trigger", false), 'the new file is read');
        Assert.AreEqual(Length, Reader.BlobLength(), 'the Blob keeps its length');
        Assert.IsTrue(
            StrPos(Reader.PdfFacts(), '[desc=desc of rel4.xml rel=Unspecified]') > 0, 'the bytes of the longer file are still there');
    end;

    [Test]
    procedure Report_SaveAsPdf_RefusedSave_LeavesTheEarlierBlobContent()
    var
        Length: Integer;
        Facts: Text;
    begin
        CheckOwn('ONE', Single('factur-x.xml'));
        Length := Reader.BlobLength();
        Facts := Reader.PdfFacts();

        State.Reset();
        State.SetOwn('PRIMOTHER');
        Assert.AreEqual(
            'save=ERR{An electronic invoice requires exactly one invoice attachment named ''factur-x.xml'' or ''xrechnung.xml''. The primary document must match this attachment.}code=ReportSaveAs|hasvalue=true',
            Reader.ObserveOverEarlierContent(Report::"PAT Own Trigger", false), 'refused save');
        Assert.AreEqual(Length, Reader.BlobLength(), 'the Blob keeps its length');
        Assert.AreEqual(Facts, Reader.PdfFacts(), 'the Blob keeps the earlier file');
    end;

    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
        State.Reset();
    end;

    local procedure Run(ReportId: Integer; OwnScenario: Text; ExtScenario: Text; UseVariable: Boolean; Expected: Text)
    begin
        Initialize();
        State.SetOwn(OwnScenario);
        State.SetExt(ExtScenario);
        Assert.AreEqual(Expected, Reader.Observe(ReportId, UseVariable), OwnScenario + ' / ' + ExtScenario);
    end;

    local procedure CheckOwn(Scenario: Text; Expected: Text)
    begin
        Run(Report::"PAT Own Trigger", Scenario, '', false, Expected);
    end;

    local procedure CheckNested(InnerScenario: Text; InnerExpected: Text)
    begin
        Initialize();
        State.SetOwn('ALPHA');
        State.SetPost(InnerScenario);
        Assert.AreEqual(
            'save=ok|count=1|names=[alpha.txt]|found=true|len=35|content=' + Payload.Content('alpha.txt'),
            Reader.Observe(Report::"PAT Own Trigger", false), 'outer run');
        Assert.AreEqual(
            'pre(ALPHA,none);post;pre(' + InnerScenario + ',none);post;inner:' + InnerExpected + ';',
            State.GetLog(), 'inner run');
    end;

    local procedure CheckFacts(Scenario: Text; Description: Text; Relationship: Text; SubType: Text)
    begin
        CheckOwn(Scenario, Single('factur-x.xml'));
        Assert.AreEqual(
            'specs=[desc=' + Description + ' rel=' + Relationship + '] types=[' + SubType + '] xmp= catalogAF=false',
            Reader.PdfFacts(), 'PDF objects');
    end;

    local procedure CheckPlainFacts()
    begin
        Assert.AreEqual(
            'specs=[desc=desc of factur-x.xml rel=Source] types=[/Subtype/text#2Fxml] xmp= catalogAF=false',
            Reader.PdfFacts(), 'PDF objects');
    end;

    local procedure Listed(Name: Text): Text
    begin
        exit('save=ok|count=1|names=[' + Name + ']');
    end;

    // One file, returned by GetDocumentAttachmentStream with its whole content.
    local procedure Single(Name: Text): Text
    begin
        exit(Listed(Name) + '|found=true|len=' + Format(Utf8Length(Name), 0, 9) + '|content=' + Payload.Content(Name));
    end;

    local procedure Pair(Returned: Text): Text
    begin
        exit('save=ok|count=2|names=[first.bin][second.bin]|found=true|len=' + Format(Utf8Length(Returned), 0, 9) +
            '|content=' + Payload.Content(Returned));
    end;

    local procedure Three(): Text
    begin
        exit('save=ok|count=3|names=[Alpha.csv][notes.txt][xrechnung.xml]|found=true|len=39|content=' + Payload.Content('xrechnung.xml'));
    end;

    local procedure Utf8Length(Name: Text): Integer
    var
        Blob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        Blob.CreateOutStream(OutStr, TextEncoding::UTF8);
        OutStr.WriteText(Payload.Content(Name));
        exit(Blob.Length());
    end;
}
