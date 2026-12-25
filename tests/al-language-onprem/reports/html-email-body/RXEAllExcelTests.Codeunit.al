// A report column whose source or AutoFormatExpression raises an error, per layout set and layout selection
// (al-runner 6924). Each test seeds its selection, so a held design-time layout name is there for its one save.
// Measured on the 28 series, minor 5. The log: 's' the column source ran, 'f' the format procedure ran, 'd' the
// request page handler returned.
codeunit 98798 "RXE All Excel Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Run: Codeunit "RXE Run";
        Log: Codeunit "RXE Log ME";
        Assert: Codeunit Assert;
        Route: Text;

    [Test]
    procedure ME_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", '', ReportFormat::Xml, 'SRC'), 'ME_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure ME_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE ME", '', ReportFormat::Pdf, 'SRC'), 'ME_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure ME_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE ME", '', ReportFormat::Word, 'SRC'), 'ME_NoSelection_Word_SRC');
    end;

    [Test]
    procedure ME_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", '', ReportFormat::Excel, 'SRC'), 'ME_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure ME_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE ME", '', ReportFormat::Html, 'SRC'), 'ME_NoSelection_Html_SRC');
    end;

    [Test]
    procedure ME_CompanyWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'CW', ReportFormat::Xml, 'SRC'), 'ME_CompanyWord_Xml_SRC');
    end;

    [Test]
    procedure ME_CompanyWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'CW', ReportFormat::Pdf, 'SRC'), 'ME_CompanyWord_Pdf_SRC');
    end;

    [Test]
    procedure ME_CompanyWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'CW', ReportFormat::Word, 'SRC'), 'ME_CompanyWord_Word_SRC');
    end;

    [Test]
    procedure ME_CompanyWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE ME", 'CW', ReportFormat::Excel, 'SRC'), 'ME_CompanyWord_Excel_SRC');
    end;

    [Test]
    procedure ME_CompanyWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'CW', ReportFormat::Html, 'SRC'), 'ME_CompanyWord_Html_SRC');
    end;

    [Test]
    procedure ME_CompanyRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'CR', ReportFormat::Xml, 'SRC'), 'ME_CompanyRdlc_Xml_SRC');
    end;

    [Test]
    procedure ME_CompanyRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'CR', ReportFormat::Pdf, 'SRC'), 'ME_CompanyRdlc_Pdf_SRC');
    end;

    [Test]
    procedure ME_CompanyRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'CR', ReportFormat::Word, 'SRC'), 'ME_CompanyRdlc_Word_SRC');
    end;

    [Test]
    procedure ME_CompanyRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'CR', ReportFormat::Excel, 'SRC'), 'ME_CompanyRdlc_Excel_SRC');
    end;

    [Test]
    procedure ME_CompanyRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE ME", 'CR', ReportFormat::Html, 'SRC'), 'ME_CompanyRdlc_Html_SRC');
    end;

    [Test]
    procedure ME_TenantRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'TR', ReportFormat::Xml, 'SRC'), 'ME_TenantRdlc_Xml_SRC');
    end;

    [Test]
    procedure ME_TenantRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'TR', ReportFormat::Pdf, 'SRC'), 'ME_TenantRdlc_Pdf_SRC');
    end;

    [Test]
    procedure ME_TenantRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'TR', ReportFormat::Word, 'SRC'), 'ME_TenantRdlc_Word_SRC');
    end;

    [Test]
    procedure ME_TenantRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'TR', ReportFormat::Excel, 'SRC'), 'ME_TenantRdlc_Excel_SRC');
    end;

    [Test]
    procedure ME_TenantRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE ME", 'TR', ReportFormat::Html, 'SRC'), 'ME_TenantRdlc_Html_SRC');
    end;

    [Test]
    procedure ME_TenantWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'TW', ReportFormat::Xml, 'SRC'), 'ME_TenantWord_Xml_SRC');
    end;

    [Test]
    procedure ME_TenantWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'TW', ReportFormat::Pdf, 'SRC'), 'ME_TenantWord_Pdf_SRC');
    end;

    [Test]
    procedure ME_TenantWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'TW', ReportFormat::Word, 'SRC'), 'ME_TenantWord_Word_SRC');
    end;

    [Test]
    procedure ME_TenantWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE ME", 'TW', ReportFormat::Excel, 'SRC'), 'ME_TenantWord_Excel_SRC');
    end;

    [Test]
    procedure ME_TenantWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'TW', ReportFormat::Html, 'SRC'), 'ME_TenantWord_Html_SRC');
    end;

    [Test]
    procedure ME_TenantExcel_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'TE', ReportFormat::Xml, 'SRC'), 'ME_TenantExcel_Xml_SRC');
    end;

    [Test]
    procedure ME_TenantExcel_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE ME", 'TE', ReportFormat::Pdf, 'SRC'), 'ME_TenantExcel_Pdf_SRC');
    end;

    [Test]
    procedure ME_TenantExcel_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE ME", 'TE', ReportFormat::Word, 'SRC'), 'ME_TenantExcel_Word_SRC');
    end;

    [Test]
    procedure ME_TenantExcel_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'TE', ReportFormat::Excel, 'SRC'), 'ME_TenantExcel_Excel_SRC');
    end;

    [Test]
    procedure ME_TenantExcel_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE ME", 'TE', ReportFormat::Html, 'SRC'), 'ME_TenantExcel_Html_SRC');
    end;

    [Test]
    procedure ME_TenantCustom_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'TC', ReportFormat::Xml, 'SRC'), 'ME_TenantCustom_Xml_SRC');
    end;

    [Test]
    procedure ME_TenantCustom_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'TC', ReportFormat::Pdf, 'SRC'), 'ME_TenantCustom_Pdf_SRC');
    end;

    [Test]
    procedure ME_TenantCustom_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'TC', ReportFormat::Word, 'SRC'), 'ME_TenantCustom_Word_SRC');
    end;

    [Test]
    procedure ME_TenantCustom_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'TC', ReportFormat::Excel, 'SRC'), 'ME_TenantCustom_Excel_SRC');
    end;

    [Test]
    procedure ME_TenantCustom_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'TC', ReportFormat::Html, 'SRC'), 'ME_TenantCustom_Html_SRC');
    end;

    [Test]
    procedure ME_HeldRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'DR', ReportFormat::Xml, 'SRC'), 'ME_HeldRdlc_Xml_SRC');
    end;

    [Test]
    procedure ME_HeldRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'DR', ReportFormat::Pdf, 'SRC'), 'ME_HeldRdlc_Pdf_SRC');
    end;

    [Test]
    procedure ME_HeldRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'DR', ReportFormat::Word, 'SRC'), 'ME_HeldRdlc_Word_SRC');
    end;

    [Test]
    procedure ME_HeldRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'DR', ReportFormat::Excel, 'SRC'), 'ME_HeldRdlc_Excel_SRC');
    end;

    [Test]
    procedure ME_HeldRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE ME", 'DR', ReportFormat::Html, 'SRC'), 'ME_HeldRdlc_Html_SRC');
    end;

    [Test]
    procedure ME_HeldWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'DW', ReportFormat::Xml, 'SRC'), 'ME_HeldWord_Xml_SRC');
    end;

    [Test]
    procedure ME_HeldWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'DW', ReportFormat::Pdf, 'SRC'), 'ME_HeldWord_Pdf_SRC');
    end;

    [Test]
    procedure ME_HeldWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'DW', ReportFormat::Word, 'SRC'), 'ME_HeldWord_Word_SRC');
    end;

    [Test]
    procedure ME_HeldWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE ME", 'DW', ReportFormat::Excel, 'SRC'), 'ME_HeldWord_Excel_SRC');
    end;

    [Test]
    procedure ME_HeldWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'DW', ReportFormat::Html, 'SRC'), 'ME_HeldWord_Html_SRC');
    end;

    [Test]
    procedure ME_HeldExcel_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'DE', ReportFormat::Xml, 'SRC'), 'ME_HeldExcel_Xml_SRC');
    end;

    [Test]
    procedure ME_HeldExcel_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE ME", 'DE', ReportFormat::Pdf, 'SRC'), 'ME_HeldExcel_Pdf_SRC');
    end;

    [Test]
    procedure ME_HeldExcel_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE ME", 'DE', ReportFormat::Word, 'SRC'), 'ME_HeldExcel_Word_SRC');
    end;

    [Test]
    procedure ME_HeldExcel_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'DE', ReportFormat::Excel, 'SRC'), 'ME_HeldExcel_Excel_SRC');
    end;

    [Test]
    procedure ME_HeldExcel_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE ME", 'DE', ReportFormat::Html, 'SRC'), 'ME_HeldExcel_Html_SRC');
    end;

    [Test]
    procedure ME_HeldCustom_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'DC', ReportFormat::Xml, 'SRC'), 'ME_HeldCustom_Xml_SRC');
    end;

    [Test]
    procedure ME_HeldCustom_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'DC', ReportFormat::Pdf, 'SRC'), 'ME_HeldCustom_Pdf_SRC');
    end;

    [Test]
    procedure ME_HeldCustom_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'DC', ReportFormat::Word, 'SRC'), 'ME_HeldCustom_Word_SRC');
    end;

    [Test]
    procedure ME_HeldCustom_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'DC', ReportFormat::Excel, 'SRC'), 'ME_HeldCustom_Excel_SRC');
    end;

    [Test]
    procedure ME_HeldCustom_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'DC', ReportFormat::Html, 'SRC'), 'ME_HeldCustom_Html_SRC');
    end;

    [Test]
    procedure ME_HeldUser_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'U', ReportFormat::Xml, 'SRC'), 'ME_HeldUser_Xml_SRC');
    end;

    [Test]
    procedure ME_HeldUser_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'U', ReportFormat::Pdf, 'SRC'), 'ME_HeldUser_Pdf_SRC');
    end;

    [Test]
    procedure ME_HeldUser_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'U', ReportFormat::Word, 'SRC'), 'ME_HeldUser_Word_SRC');
    end;

    [Test]
    procedure ME_HeldUser_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE ME", 'U', ReportFormat::Excel, 'SRC'), 'ME_HeldUser_Excel_SRC');
    end;

    [Test]
    procedure ME_HeldUser_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE ME", 'U', ReportFormat::Html, 'SRC'), 'ME_HeldUser_Html_SRC');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_CompanyWord_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'CW'), 'ME_CompanyWord_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_CompanyWord_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'CW'), 'ME_CompanyWord_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_CompanyWord_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:d:ReportUnsupportedFormat', Page('Excel', 'CW'), 'ME_CompanyWord_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_CompanyWord_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'CW'), 'ME_CompanyWord_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_CompanyRdlc_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'CR'), 'ME_CompanyRdlc_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_CompanyRdlc_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'CR'), 'ME_CompanyRdlc_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_CompanyRdlc_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Excel', 'CR'), 'ME_CompanyRdlc_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_CompanyRdlc_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'CR'), 'ME_CompanyRdlc_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_TenantRdlc_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'TR'), 'ME_TenantRdlc_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_TenantRdlc_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'TR'), 'ME_TenantRdlc_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_TenantRdlc_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Excel', 'TR'), 'ME_TenantRdlc_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_TenantRdlc_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'TR'), 'ME_TenantRdlc_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_TenantWord_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'TW'), 'ME_TenantWord_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_TenantWord_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'TW'), 'ME_TenantWord_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_TenantWord_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:d:ReportUnsupportedFormat', Page('Excel', 'TW'), 'ME_TenantWord_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_TenantWord_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'TW'), 'ME_TenantWord_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_TenantExcel_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'TE'), 'ME_TenantExcel_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_TenantExcel_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:d:ReportUnsupportedFormat', Page('Pdf', 'TE'), 'ME_TenantExcel_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_TenantExcel_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Excel', 'TE'), 'ME_TenantExcel_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_TenantExcel_PageWord_FMT()
    begin
        Assert.AreEqual('failed:d:ReportUnsupportedFormat', Page('Word', 'TE'), 'ME_TenantExcel_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_TenantCustom_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'TC'), 'ME_TenantCustom_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_TenantCustom_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'TC'), 'ME_TenantCustom_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_TenantCustom_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Excel', 'TC'), 'ME_TenantCustom_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure ME_TenantCustom_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'TC'), 'ME_TenantCustom_PageWord_FMT');
    end;

    local procedure Save(Id: Integer; Selection: Text; Format: ReportFormat; Mode: Text): Text
    var
        Blob: Record "RX Cnt Blob" temporary;
        Design: Codeunit "Design-time Report Selection";
        O: OutStream;
        Ok: Boolean;
        Result: Text;
    begin
        Run.Seed(Id, Selection);
        ClearLastError();
        Log.Reset(Mode);
        Blob.Data.CreateOutStream(O);
        Ok := Report.SaveAs(Id, '', Format, O);
        Result := Run.Outcome(Ok, Log.Get());
        Design.SetSelectedLayout('');
        exit(Result);
    end;

    local procedure Page(NewRoute: Text; Selection: Text): Text
    begin
        Run.Seed(Report::"RXE ME", Selection);
        ClearLastError();
        Log.Reset('FMT');
        Route := NewRoute;
        asserterror begin
            Report.Run(Report::"RXE ME", true);
            Error('NOERR');
        end;
        if GetLastErrorText() = 'NOERR' then
            exit(Run.Outcome(true, Log.Get()));
        exit(Run.Outcome(false, Log.Get()));
    end;

    [RequestPageHandler]
    procedure HPage(var RequestPage: TestRequestPage "RXE ME")
    begin
        case Route of
            'Xml':
                RequestPage.SaveAsXml(TemporaryPath() + 'rxe1.xml', TemporaryPath() + 'rxe2.xml');
            'Pdf':
                RequestPage.SaveAsPdf(TemporaryPath() + 'rxe.pdf');
            'Excel':
                RequestPage.SaveAsExcel(TemporaryPath() + 'rxe.xlsx');
            'Word':
                RequestPage.SaveAsWord(TemporaryPath() + 'rxe.docx');
        end;
        Log.Add('d');
    end;
}
