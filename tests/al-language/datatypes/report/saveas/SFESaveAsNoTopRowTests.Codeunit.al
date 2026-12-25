// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: tables 80233 - 80234 and reports 80236 - 80239 of SfeFixtures.al, codeunit SFE Log (80235); codeunits Assert and Temp Blob
// Probe (al-runner issue 11493): Report.SaveAs to a stream when the top data item reads no row because of its own DataItemTableView together
//   with the record passed. The shape is an order print that a caller saves for a document of another type.
//   Reports, all with a header item (view: Document Type = const(1)), a linked line item and two Integer items below it:
//   - SFE Order: the shape of a standard order print: three Word layouts, OnInitReport, OnPostReport, a request page with SaveValues, triggers in the items;
//   - SFE Trig: the same items and triggers with one Word layout, no OnInitReport and no request page;
//   - SFE Plain: the same items with one Word layout and no trigger at all;
//   - SFE Rdlc: the declaration of SFE Order with one RDLC layout.
//   Ways, with one header and one line of type 2 stored, and one of type 1 except for NoRecord:
//   - OtherType: a RecordRef on the stored header of type 2 (the view of the item asks for type 1);
//   - NoSuchNo: a RecordRef filtered to type 1 and a No. that is not stored;
//   - NoRecord: no RecordRef; only the header of type 2 is stored;
//   - Matching: a RecordRef on the stored header of type 1 (the control).
//   Forms: the answer used (Ok := Report.SaveAs(..)) and the statement. Formats: Pdf, Word, Html; the RDLC report Pdf and Word.
//   Each test asserts one text: the answer (Yes or No; completed or raised), the last error text and code, whether the stream holds bytes,
//   and which triggers of the report ran, in order.
// Results: predicted from the measured cells named below; the CI run of this branch decides them.
// Measured before, not repeated: a top item on Integer with a view that matches no row, on an empty table, or ended by Break
//   (RPTSaveNestRowsTests.Codeunit.al, RPTSaveBrMixHelper.Codeunit.al); a RecordRef filtered to no row as Html on a report without triggers
//   (RXRvwRaiseTests.Codeunit.al).
// Not measured: Excel and Xml; the RDLC report as Html, which is refused before the report runs; request parameters; a report extension.
// BC versions: 27 - 29

codeunit 80240 "SFE SaveAs No Top Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "SFE Log";
        Target: Codeunit "Temp Blob";
        Answer: Text;

    [Test]
    procedure Report_SaveAs_Order_OtherType_Pdf_Used_ReturnsFalse_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record passed is of another type than the view of the top item, saved as Pdf with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Order", ReportFormat::Pdf, 'OtherType');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_OtherType_Pdf_Statement_Raises_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record passed is of another type than the view of the top item, saved as Pdf as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Order", ReportFormat::Pdf, 'OtherType');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_OtherType_Word_Used_ReturnsFalse_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record passed is of another type than the view of the top item, saved as Word with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Order", ReportFormat::Word, 'OtherType');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_OtherType_Word_Statement_Raises_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record passed is of another type than the view of the top item, saved as Word as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Order", ReportFormat::Word, 'OtherType');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_OtherType_Html_Used_ReturnsFalse_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record passed is of another type than the view of the top item, saved as Html with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Order", ReportFormat::Html, 'OtherType');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_OtherType_Html_Statement_Raises_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record passed is of another type than the view of the top item, saved as Html as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Order", ReportFormat::Html, 'OtherType');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_NoSuchNo_Pdf_Used_ReturnsFalse_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record filter matches no row, saved as Pdf with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Order", ReportFormat::Pdf, 'NoSuchNo');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_NoSuchNo_Pdf_Statement_Raises_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record filter matches no row, saved as Pdf as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Order", ReportFormat::Pdf, 'NoSuchNo');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_NoSuchNo_Word_Used_ReturnsFalse_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record filter matches no row, saved as Word with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Order", ReportFormat::Word, 'NoSuchNo');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_NoSuchNo_Word_Statement_Raises_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record filter matches no row, saved as Word as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Order", ReportFormat::Word, 'NoSuchNo');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_NoSuchNo_Html_Used_ReturnsFalse_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record filter matches no row, saved as Html with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Order", ReportFormat::Html, 'NoSuchNo');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_NoSuchNo_Html_Statement_Raises_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record filter matches no row, saved as Html as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Order", ReportFormat::Html, 'NoSuchNo');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_NoRecord_Pdf_Used_ReturnsFalse_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, no record passed and no row for the view, saved as Pdf with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Order", ReportFormat::Pdf, 'NoRecord');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_NoRecord_Pdf_Statement_Raises_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, no record passed and no row for the view, saved as Pdf as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Order", ReportFormat::Pdf, 'NoRecord');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_NoRecord_Word_Used_ReturnsFalse_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, no record passed and no row for the view, saved as Word with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Order", ReportFormat::Word, 'NoRecord');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_NoRecord_Word_Statement_Raises_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, no record passed and no row for the view, saved as Word as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Order", ReportFormat::Word, 'NoRecord');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_NoRecord_Html_Used_ReturnsFalse_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, no record passed and no row for the view, saved as Html with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Order", ReportFormat::Html, 'NoRecord');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_NoRecord_Html_Statement_Raises_NothingWritten()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, no record passed and no row for the view, saved as Html as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Order", ReportFormat::Html, 'NoRecord');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_Matching_Pdf_Used_ReturnsTrue()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record passed matches the view, saved as Pdf with the answer used: returns true.
    begin
        Initialize();
        SaveUsed(Report::"SFE Order", ReportFormat::Pdf, 'Matching');
        Assert.AreEqual('answer=Yes; error=; code=; bytes=Yes; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>Head.Get>Line.Pre>Line.Get>Totals.Get>Vat.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_Matching_Pdf_Statement_Completes()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record passed matches the view, saved as Pdf as a statement: completes.
    begin
        Initialize();
        SaveStatement(Report::"SFE Order", ReportFormat::Pdf, 'Matching');
        Answer := 'completed';
        Assert.AreEqual('answer=completed; error=; code=; bytes=Yes; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>Head.Get>Line.Pre>Line.Get>Totals.Get>Vat.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_Matching_Word_Used_ReturnsTrue()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record passed matches the view, saved as Word with the answer used: returns true.
    begin
        Initialize();
        SaveUsed(Report::"SFE Order", ReportFormat::Word, 'Matching');
        Assert.AreEqual('answer=Yes; error=; code=; bytes=Yes; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>Head.Get>Line.Pre>Line.Get>Totals.Get>Vat.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_Matching_Word_Statement_Completes()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record passed matches the view, saved as Word as a statement: completes.
    begin
        Initialize();
        SaveStatement(Report::"SFE Order", ReportFormat::Word, 'Matching');
        Answer := 'completed';
        Assert.AreEqual('answer=completed; error=; code=; bytes=Yes; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>Head.Get>Line.Pre>Line.Get>Totals.Get>Vat.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_Matching_Html_Used_ReturnsTrue()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record passed matches the view, saved as Html with the answer used: returns true.
    begin
        Initialize();
        SaveUsed(Report::"SFE Order", ReportFormat::Html, 'Matching');
        Assert.AreEqual('answer=Yes; error=; code=; bytes=Yes; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>Head.Get>Line.Pre>Line.Get>Totals.Get>Vat.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Order_Matching_Html_Statement_Completes()
    // CLAIM: an order print with three Word layouts, a request page and report triggers, the record passed matches the view, saved as Html as a statement: completes.
    begin
        Initialize();
        SaveStatement(Report::"SFE Order", ReportFormat::Html, 'Matching');
        Answer := 'completed';
        Assert.AreEqual('answer=completed; error=; code=; bytes=Yes; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>Head.Get>Line.Pre>Line.Get>Totals.Get>Vat.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_OtherType_Pdf_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, the record passed is of another type than the view of the top item, saved as Pdf with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Trig", ReportFormat::Pdf, 'OtherType');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_OtherType_Pdf_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, the record passed is of another type than the view of the top item, saved as Pdf as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Trig", ReportFormat::Pdf, 'OtherType');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_OtherType_Word_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, the record passed is of another type than the view of the top item, saved as Word with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Trig", ReportFormat::Word, 'OtherType');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_OtherType_Word_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, the record passed is of another type than the view of the top item, saved as Word as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Trig", ReportFormat::Word, 'OtherType');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_OtherType_Html_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, the record passed is of another type than the view of the top item, saved as Html with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Trig", ReportFormat::Html, 'OtherType');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_OtherType_Html_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, the record passed is of another type than the view of the top item, saved as Html as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Trig", ReportFormat::Html, 'OtherType');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_NoSuchNo_Pdf_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, the record filter matches no row, saved as Pdf with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Trig", ReportFormat::Pdf, 'NoSuchNo');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_NoSuchNo_Pdf_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, the record filter matches no row, saved as Pdf as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Trig", ReportFormat::Pdf, 'NoSuchNo');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_NoSuchNo_Word_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, the record filter matches no row, saved as Word with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Trig", ReportFormat::Word, 'NoSuchNo');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_NoSuchNo_Word_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, the record filter matches no row, saved as Word as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Trig", ReportFormat::Word, 'NoSuchNo');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_NoSuchNo_Html_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, the record filter matches no row, saved as Html with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Trig", ReportFormat::Html, 'NoSuchNo');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_NoSuchNo_Html_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, the record filter matches no row, saved as Html as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Trig", ReportFormat::Html, 'NoSuchNo');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_NoRecord_Pdf_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, no record passed and no row for the view, saved as Pdf with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Trig", ReportFormat::Pdf, 'NoRecord');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_NoRecord_Pdf_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, no record passed and no row for the view, saved as Pdf as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Trig", ReportFormat::Pdf, 'NoRecord');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_NoRecord_Word_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, no record passed and no row for the view, saved as Word with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Trig", ReportFormat::Word, 'NoRecord');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_NoRecord_Word_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, no record passed and no row for the view, saved as Word as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Trig", ReportFormat::Word, 'NoRecord');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_NoRecord_Html_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, no record passed and no row for the view, saved as Html with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Trig", ReportFormat::Html, 'NoRecord');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_NoRecord_Html_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and triggers, no record passed and no row for the view, saved as Html as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Trig", ReportFormat::Html, 'NoRecord');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=OnPreReport>Head.Pre', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_Matching_Pdf_Used_ReturnsTrue()
    // CLAIM: a report with one Word layout and triggers, the record passed matches the view, saved as Pdf with the answer used: returns true.
    begin
        Initialize();
        SaveUsed(Report::"SFE Trig", ReportFormat::Pdf, 'Matching');
        Assert.AreEqual('answer=Yes; error=; code=; bytes=Yes; log=OnPreReport>Head.Pre>Head.Get>Line.Pre>Line.Get>Totals.Get>Vat.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_Matching_Pdf_Statement_Completes()
    // CLAIM: a report with one Word layout and triggers, the record passed matches the view, saved as Pdf as a statement: completes.
    begin
        Initialize();
        SaveStatement(Report::"SFE Trig", ReportFormat::Pdf, 'Matching');
        Answer := 'completed';
        Assert.AreEqual('answer=completed; error=; code=; bytes=Yes; log=OnPreReport>Head.Pre>Head.Get>Line.Pre>Line.Get>Totals.Get>Vat.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_Matching_Word_Used_ReturnsTrue()
    // CLAIM: a report with one Word layout and triggers, the record passed matches the view, saved as Word with the answer used: returns true.
    begin
        Initialize();
        SaveUsed(Report::"SFE Trig", ReportFormat::Word, 'Matching');
        Assert.AreEqual('answer=Yes; error=; code=; bytes=Yes; log=OnPreReport>Head.Pre>Head.Get>Line.Pre>Line.Get>Totals.Get>Vat.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_Matching_Word_Statement_Completes()
    // CLAIM: a report with one Word layout and triggers, the record passed matches the view, saved as Word as a statement: completes.
    begin
        Initialize();
        SaveStatement(Report::"SFE Trig", ReportFormat::Word, 'Matching');
        Answer := 'completed';
        Assert.AreEqual('answer=completed; error=; code=; bytes=Yes; log=OnPreReport>Head.Pre>Head.Get>Line.Pre>Line.Get>Totals.Get>Vat.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_Matching_Html_Used_ReturnsTrue()
    // CLAIM: a report with one Word layout and triggers, the record passed matches the view, saved as Html with the answer used: returns true.
    begin
        Initialize();
        SaveUsed(Report::"SFE Trig", ReportFormat::Html, 'Matching');
        Assert.AreEqual('answer=Yes; error=; code=; bytes=Yes; log=OnPreReport>Head.Pre>Head.Get>Line.Pre>Line.Get>Totals.Get>Vat.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Trig_Matching_Html_Statement_Completes()
    // CLAIM: a report with one Word layout and triggers, the record passed matches the view, saved as Html as a statement: completes.
    begin
        Initialize();
        SaveStatement(Report::"SFE Trig", ReportFormat::Html, 'Matching');
        Answer := 'completed';
        Assert.AreEqual('answer=completed; error=; code=; bytes=Yes; log=OnPreReport>Head.Pre>Head.Get>Line.Pre>Line.Get>Totals.Get>Vat.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_OtherType_Pdf_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, the record passed is of another type than the view of the top item, saved as Pdf with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Plain", ReportFormat::Pdf, 'OtherType');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_OtherType_Pdf_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, the record passed is of another type than the view of the top item, saved as Pdf as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Plain", ReportFormat::Pdf, 'OtherType');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_OtherType_Word_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, the record passed is of another type than the view of the top item, saved as Word with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Plain", ReportFormat::Word, 'OtherType');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_OtherType_Word_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, the record passed is of another type than the view of the top item, saved as Word as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Plain", ReportFormat::Word, 'OtherType');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_OtherType_Html_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, the record passed is of another type than the view of the top item, saved as Html with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Plain", ReportFormat::Html, 'OtherType');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_OtherType_Html_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, the record passed is of another type than the view of the top item, saved as Html as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Plain", ReportFormat::Html, 'OtherType');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_NoSuchNo_Pdf_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, the record filter matches no row, saved as Pdf with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Plain", ReportFormat::Pdf, 'NoSuchNo');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_NoSuchNo_Pdf_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, the record filter matches no row, saved as Pdf as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Plain", ReportFormat::Pdf, 'NoSuchNo');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_NoSuchNo_Word_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, the record filter matches no row, saved as Word with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Plain", ReportFormat::Word, 'NoSuchNo');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_NoSuchNo_Word_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, the record filter matches no row, saved as Word as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Plain", ReportFormat::Word, 'NoSuchNo');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_NoSuchNo_Html_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, the record filter matches no row, saved as Html with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Plain", ReportFormat::Html, 'NoSuchNo');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_NoSuchNo_Html_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, the record filter matches no row, saved as Html as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Plain", ReportFormat::Html, 'NoSuchNo');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_NoRecord_Pdf_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, no record passed and no row for the view, saved as Pdf with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Plain", ReportFormat::Pdf, 'NoRecord');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_NoRecord_Pdf_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, no record passed and no row for the view, saved as Pdf as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Plain", ReportFormat::Pdf, 'NoRecord');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_NoRecord_Word_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, no record passed and no row for the view, saved as Word with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Plain", ReportFormat::Word, 'NoRecord');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_NoRecord_Word_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, no record passed and no row for the view, saved as Word as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Plain", ReportFormat::Word, 'NoRecord');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_NoRecord_Html_Used_ReturnsFalse_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, no record passed and no row for the view, saved as Html with the answer used: returns false with ReportResultEmpty, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Plain", ReportFormat::Html, 'NoRecord');
        Assert.AreEqual('answer=No; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_NoRecord_Html_Statement_Raises_NothingWritten()
    // CLAIM: a report with one Word layout and no trigger, no record passed and no row for the view, saved as Html as a statement: raises ReportResultEmpty, nothing is written.
    begin
        Initialize();
        asserterror SaveStatement(Report::"SFE Plain", ReportFormat::Html, 'NoRecord');
        Answer := 'raised';
        Assert.AreEqual('answer=raised; error=The report couldn’t be generated, because it was empty. Adjust your filters and try again.; code=ReportResultEmpty; bytes=No; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_Matching_Pdf_Used_ReturnsTrue()
    // CLAIM: a report with one Word layout and no trigger, the record passed matches the view, saved as Pdf with the answer used: returns true.
    begin
        Initialize();
        SaveUsed(Report::"SFE Plain", ReportFormat::Pdf, 'Matching');
        Assert.AreEqual('answer=Yes; error=; code=; bytes=Yes; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_Matching_Pdf_Statement_Completes()
    // CLAIM: a report with one Word layout and no trigger, the record passed matches the view, saved as Pdf as a statement: completes.
    begin
        Initialize();
        SaveStatement(Report::"SFE Plain", ReportFormat::Pdf, 'Matching');
        Answer := 'completed';
        Assert.AreEqual('answer=completed; error=; code=; bytes=Yes; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_Matching_Word_Used_ReturnsTrue()
    // CLAIM: a report with one Word layout and no trigger, the record passed matches the view, saved as Word with the answer used: returns true.
    begin
        Initialize();
        SaveUsed(Report::"SFE Plain", ReportFormat::Word, 'Matching');
        Assert.AreEqual('answer=Yes; error=; code=; bytes=Yes; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_Matching_Word_Statement_Completes()
    // CLAIM: a report with one Word layout and no trigger, the record passed matches the view, saved as Word as a statement: completes.
    begin
        Initialize();
        SaveStatement(Report::"SFE Plain", ReportFormat::Word, 'Matching');
        Answer := 'completed';
        Assert.AreEqual('answer=completed; error=; code=; bytes=Yes; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_Matching_Html_Used_ReturnsTrue()
    // CLAIM: a report with one Word layout and no trigger, the record passed matches the view, saved as Html with the answer used: returns true.
    begin
        Initialize();
        SaveUsed(Report::"SFE Plain", ReportFormat::Html, 'Matching');
        Assert.AreEqual('answer=Yes; error=; code=; bytes=Yes; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Plain_Matching_Html_Statement_Completes()
    // CLAIM: a report with one Word layout and no trigger, the record passed matches the view, saved as Html as a statement: completes.
    begin
        Initialize();
        SaveStatement(Report::"SFE Plain", ReportFormat::Html, 'Matching');
        Answer := 'completed';
        Assert.AreEqual('answer=completed; error=; code=; bytes=Yes; log=', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Rdlc_OtherType_Pdf_Used_ReturnsTrue_NothingWritten()
    // CLAIM: the order print with an RDLC layout, the record passed is of another type than the view of the top item, saved as Pdf with the answer used: returns true, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Rdlc", ReportFormat::Pdf, 'OtherType');
        Assert.AreEqual('answer=Yes; error=; code=; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Rdlc_OtherType_Pdf_Statement_Completes_NothingWritten()
    // CLAIM: the order print with an RDLC layout, the record passed is of another type than the view of the top item, saved as Pdf as a statement: completes, nothing is written.
    begin
        Initialize();
        SaveStatement(Report::"SFE Rdlc", ReportFormat::Pdf, 'OtherType');
        Answer := 'completed';
        Assert.AreEqual('answer=completed; error=; code=; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Rdlc_OtherType_Word_Used_ReturnsTrue_NothingWritten()
    // CLAIM: the order print with an RDLC layout, the record passed is of another type than the view of the top item, saved as Word with the answer used: returns true, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Rdlc", ReportFormat::Word, 'OtherType');
        Assert.AreEqual('answer=Yes; error=; code=; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Rdlc_OtherType_Word_Statement_Completes_NothingWritten()
    // CLAIM: the order print with an RDLC layout, the record passed is of another type than the view of the top item, saved as Word as a statement: completes, nothing is written.
    begin
        Initialize();
        SaveStatement(Report::"SFE Rdlc", ReportFormat::Word, 'OtherType');
        Answer := 'completed';
        Assert.AreEqual('answer=completed; error=; code=; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Rdlc_NoSuchNo_Pdf_Used_ReturnsTrue_NothingWritten()
    // CLAIM: the order print with an RDLC layout, the record filter matches no row, saved as Pdf with the answer used: returns true, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Rdlc", ReportFormat::Pdf, 'NoSuchNo');
        Assert.AreEqual('answer=Yes; error=; code=; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Rdlc_NoSuchNo_Pdf_Statement_Completes_NothingWritten()
    // CLAIM: the order print with an RDLC layout, the record filter matches no row, saved as Pdf as a statement: completes, nothing is written.
    begin
        Initialize();
        SaveStatement(Report::"SFE Rdlc", ReportFormat::Pdf, 'NoSuchNo');
        Answer := 'completed';
        Assert.AreEqual('answer=completed; error=; code=; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Rdlc_NoSuchNo_Word_Used_ReturnsTrue_NothingWritten()
    // CLAIM: the order print with an RDLC layout, the record filter matches no row, saved as Word with the answer used: returns true, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Rdlc", ReportFormat::Word, 'NoSuchNo');
        Assert.AreEqual('answer=Yes; error=; code=; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Rdlc_NoSuchNo_Word_Statement_Completes_NothingWritten()
    // CLAIM: the order print with an RDLC layout, the record filter matches no row, saved as Word as a statement: completes, nothing is written.
    begin
        Initialize();
        SaveStatement(Report::"SFE Rdlc", ReportFormat::Word, 'NoSuchNo');
        Answer := 'completed';
        Assert.AreEqual('answer=completed; error=; code=; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Rdlc_NoRecord_Pdf_Used_ReturnsTrue_NothingWritten()
    // CLAIM: the order print with an RDLC layout, no record passed and no row for the view, saved as Pdf with the answer used: returns true, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Rdlc", ReportFormat::Pdf, 'NoRecord');
        Assert.AreEqual('answer=Yes; error=; code=; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Rdlc_NoRecord_Pdf_Statement_Completes_NothingWritten()
    // CLAIM: the order print with an RDLC layout, no record passed and no row for the view, saved as Pdf as a statement: completes, nothing is written.
    begin
        Initialize();
        SaveStatement(Report::"SFE Rdlc", ReportFormat::Pdf, 'NoRecord');
        Answer := 'completed';
        Assert.AreEqual('answer=completed; error=; code=; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Rdlc_NoRecord_Word_Used_ReturnsTrue_NothingWritten()
    // CLAIM: the order print with an RDLC layout, no record passed and no row for the view, saved as Word with the answer used: returns true, nothing is written.
    begin
        Initialize();
        SaveUsed(Report::"SFE Rdlc", ReportFormat::Word, 'NoRecord');
        Assert.AreEqual('answer=Yes; error=; code=; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Rdlc_NoRecord_Word_Statement_Completes_NothingWritten()
    // CLAIM: the order print with an RDLC layout, no record passed and no row for the view, saved as Word as a statement: completes, nothing is written.
    begin
        Initialize();
        SaveStatement(Report::"SFE Rdlc", ReportFormat::Word, 'NoRecord');
        Answer := 'completed';
        Assert.AreEqual('answer=completed; error=; code=; bytes=No; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Rdlc_Matching_Pdf_Used_ReturnsTrue()
    // CLAIM: the order print with an RDLC layout, the record passed matches the view, saved as Pdf with the answer used: returns true.
    begin
        Initialize();
        SaveUsed(Report::"SFE Rdlc", ReportFormat::Pdf, 'Matching');
        Assert.AreEqual('answer=Yes; error=; code=; bytes=Yes; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>Head.Get>Line.Pre>Line.Get>Totals.Get>Vat.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Rdlc_Matching_Pdf_Statement_Completes()
    // CLAIM: the order print with an RDLC layout, the record passed matches the view, saved as Pdf as a statement: completes.
    begin
        Initialize();
        SaveStatement(Report::"SFE Rdlc", ReportFormat::Pdf, 'Matching');
        Answer := 'completed';
        Assert.AreEqual('answer=completed; error=; code=; bytes=Yes; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>Head.Get>Line.Pre>Line.Get>Totals.Get>Vat.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Rdlc_Matching_Word_Used_ReturnsTrue()
    // CLAIM: the order print with an RDLC layout, the record passed matches the view, saved as Word with the answer used: returns true.
    begin
        Initialize();
        SaveUsed(Report::"SFE Rdlc", ReportFormat::Word, 'Matching');
        Assert.AreEqual('answer=Yes; error=; code=; bytes=Yes; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>Head.Get>Line.Pre>Line.Get>Totals.Get>Vat.Pre>OnPostReport', Outcome(), 'the save');
    end;

    [Test]
    procedure Report_SaveAs_Rdlc_Matching_Word_Statement_Completes()
    // CLAIM: the order print with an RDLC layout, the record passed matches the view, saved as Word as a statement: completes.
    begin
        Initialize();
        SaveStatement(Report::"SFE Rdlc", ReportFormat::Word, 'Matching');
        Answer := 'completed';
        Assert.AreEqual('answer=completed; error=; code=; bytes=Yes; log=OnInitReport>RequestPage.Init>OnPreReport>Head.Pre>Head.Get>Line.Pre>Line.Get>Totals.Get>Vat.Pre>OnPostReport', Outcome(), 'the save');
    end;

    local procedure Initialize()
    var
        Header: Record "SFE Header";
        Line: Record "SFE Line";
    begin
        Header.DeleteAll();
        Line.DeleteAll();
        Clear(Target);
        Clear(Answer);
        Log.Reset();
        ClearLastError();
    end;

    local procedure Store(DocumentType: Integer; DocumentNo: Code[20])
    var
        Header: Record "SFE Header";
        Line: Record "SFE Line";
    begin
        Header."Document Type" := DocumentType;
        Header."No." := DocumentNo;
        Header.Insert();
        Line."Document Type" := DocumentType;
        Line."Document No." := DocumentNo;
        Line."Line No." := 10000;
        Line.Insert();
    end;

    // Stores the rows of the way and gives the RecordRef to pass; false: the way passes none.
    local procedure Prepare(Way: Text; var RecRef: RecordRef): Boolean
    var
        Header: Record "SFE Header";
    begin
        Store(2, 'TWO');
        if Way = 'NoRecord' then
            exit(false);
        Store(1, 'ONE');
        case Way of
            'OtherType':
                begin
                    Header.Get(2, 'TWO');
                    Header.SetRecFilter();
                end;
            'NoSuchNo':
                begin
                    Header.SetRange("Document Type", 1);
                    Header.SetRange("No.", 'NONE');
                end;
            'Matching':
                begin
                    Header.Get(1, 'ONE');
                    Header.SetRecFilter();
                end;
        end;
        RecRef.GetTable(Header);
        exit(true);
    end;

    local procedure SaveUsed(ReportId: Integer; Format_: ReportFormat; Way: Text)
    var
        RecRef: RecordRef;
        OutS: OutStream;
        Ok: Boolean;
    begin
        Target.CreateOutStream(OutS);
        if Prepare(Way, RecRef) then
            Ok := Report.SaveAs(ReportId, '', Format_, OutS, RecRef)
        else
            Ok := Report.SaveAs(ReportId, '', Format_, OutS);
        if Ok then
            Answer := 'Yes'
        else
            Answer := 'No';
    end;

    local procedure SaveStatement(ReportId: Integer; Format_: ReportFormat; Way: Text)
    var
        RecRef: RecordRef;
        OutS: OutStream;
    begin
        Target.CreateOutStream(OutS);
        if Prepare(Way, RecRef) then
            Report.SaveAs(ReportId, '', Format_, OutS, RecRef)
        else
            Report.SaveAs(ReportId, '', Format_, OutS);
    end;

    local procedure Outcome(): Text
    var
        Bytes: Text;
    begin
        Bytes := 'No';
        if Target.HasValue() then
            Bytes := 'Yes';
        exit('answer=' + Answer + '; error=' + GetLastErrorText() + '; code=' + GetLastErrorCode() + '; bytes=' + Bytes + '; log=' + Log.Read());
    end;
}
