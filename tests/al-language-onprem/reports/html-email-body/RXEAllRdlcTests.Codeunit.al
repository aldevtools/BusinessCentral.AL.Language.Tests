// A report column whose source or AutoFormatExpression raises an error, per layout set and layout selection
// (al-runner 6924). Each test seeds its selection, so a held design-time layout name is there for its one save.
// Measured on the 28 series, minor 5. The log: 's' the column source ran, 'f' the format procedure ran, 'd' the
// request page handler returned.
codeunit 98796 "RXE All Rdlc Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Rxe: Codeunit "RXE Run";
        Log: Codeunit "RXE Log MR";
        Assert: Codeunit Assert;
        Route: Text;

    [Test]
    procedure MR_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", '', ReportFormat::Xml, 'SRC'), 'MR_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure MR_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", '', ReportFormat::Pdf, 'SRC'), 'MR_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure MR_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", '', ReportFormat::Word, 'SRC'), 'MR_NoSelection_Word_SRC');
    end;

    [Test]
    procedure MR_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", '', ReportFormat::Excel, 'SRC'), 'MR_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure MR_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MR", '', ReportFormat::Html, 'SRC'), 'MR_NoSelection_Html_SRC');
    end;

    [Test]
    procedure MR_CompanyWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'CW', ReportFormat::Xml, 'SRC'), 'MR_CompanyWord_Xml_SRC');
    end;

    [Test]
    procedure MR_CompanyWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'CW', ReportFormat::Pdf, 'SRC'), 'MR_CompanyWord_Pdf_SRC');
    end;

    [Test]
    procedure MR_CompanyWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'CW', ReportFormat::Word, 'SRC'), 'MR_CompanyWord_Word_SRC');
    end;

    [Test]
    procedure MR_CompanyWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MR", 'CW', ReportFormat::Excel, 'SRC'), 'MR_CompanyWord_Excel_SRC');
    end;

    [Test]
    procedure MR_CompanyWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'CW', ReportFormat::Html, 'SRC'), 'MR_CompanyWord_Html_SRC');
    end;

    [Test]
    procedure MR_CompanyRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'CR', ReportFormat::Xml, 'SRC'), 'MR_CompanyRdlc_Xml_SRC');
    end;

    [Test]
    procedure MR_CompanyRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'CR', ReportFormat::Pdf, 'SRC'), 'MR_CompanyRdlc_Pdf_SRC');
    end;

    [Test]
    procedure MR_CompanyRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'CR', ReportFormat::Word, 'SRC'), 'MR_CompanyRdlc_Word_SRC');
    end;

    [Test]
    procedure MR_CompanyRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'CR', ReportFormat::Excel, 'SRC'), 'MR_CompanyRdlc_Excel_SRC');
    end;

    [Test]
    procedure MR_CompanyRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MR", 'CR', ReportFormat::Html, 'SRC'), 'MR_CompanyRdlc_Html_SRC');
    end;

    [Test]
    procedure MR_TenantRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'TR', ReportFormat::Xml, 'SRC'), 'MR_TenantRdlc_Xml_SRC');
    end;

    [Test]
    procedure MR_TenantRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'TR', ReportFormat::Pdf, 'SRC'), 'MR_TenantRdlc_Pdf_SRC');
    end;

    [Test]
    procedure MR_TenantRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'TR', ReportFormat::Word, 'SRC'), 'MR_TenantRdlc_Word_SRC');
    end;

    [Test]
    procedure MR_TenantRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'TR', ReportFormat::Excel, 'SRC'), 'MR_TenantRdlc_Excel_SRC');
    end;

    [Test]
    procedure MR_TenantRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MR", 'TR', ReportFormat::Html, 'SRC'), 'MR_TenantRdlc_Html_SRC');
    end;

    [Test]
    procedure MR_TenantWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'TW', ReportFormat::Xml, 'SRC'), 'MR_TenantWord_Xml_SRC');
    end;

    [Test]
    procedure MR_TenantWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'TW', ReportFormat::Pdf, 'SRC'), 'MR_TenantWord_Pdf_SRC');
    end;

    [Test]
    procedure MR_TenantWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'TW', ReportFormat::Word, 'SRC'), 'MR_TenantWord_Word_SRC');
    end;

    [Test]
    procedure MR_TenantWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MR", 'TW', ReportFormat::Excel, 'SRC'), 'MR_TenantWord_Excel_SRC');
    end;

    [Test]
    procedure MR_TenantWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'TW', ReportFormat::Html, 'SRC'), 'MR_TenantWord_Html_SRC');
    end;

    [Test]
    procedure MR_TenantExcel_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'TE', ReportFormat::Xml, 'SRC'), 'MR_TenantExcel_Xml_SRC');
    end;

    [Test]
    procedure MR_TenantExcel_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MR", 'TE', ReportFormat::Pdf, 'SRC'), 'MR_TenantExcel_Pdf_SRC');
    end;

    [Test]
    procedure MR_TenantExcel_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MR", 'TE', ReportFormat::Word, 'SRC'), 'MR_TenantExcel_Word_SRC');
    end;

    [Test]
    procedure MR_TenantExcel_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'TE', ReportFormat::Excel, 'SRC'), 'MR_TenantExcel_Excel_SRC');
    end;

    [Test]
    procedure MR_TenantExcel_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MR", 'TE', ReportFormat::Html, 'SRC'), 'MR_TenantExcel_Html_SRC');
    end;

    [Test]
    procedure MR_TenantCustom_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'TC', ReportFormat::Xml, 'SRC'), 'MR_TenantCustom_Xml_SRC');
    end;

    [Test]
    procedure MR_TenantCustom_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'TC', ReportFormat::Pdf, 'SRC'), 'MR_TenantCustom_Pdf_SRC');
    end;

    [Test]
    procedure MR_TenantCustom_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'TC', ReportFormat::Word, 'SRC'), 'MR_TenantCustom_Word_SRC');
    end;

    [Test]
    procedure MR_TenantCustom_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'TC', ReportFormat::Excel, 'SRC'), 'MR_TenantCustom_Excel_SRC');
    end;

    [Test]
    procedure MR_TenantCustom_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'TC', ReportFormat::Html, 'SRC'), 'MR_TenantCustom_Html_SRC');
    end;

    [Test]
    procedure MR_HeldRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'DR', ReportFormat::Xml, 'SRC'), 'MR_HeldRdlc_Xml_SRC');
    end;

    [Test]
    procedure MR_HeldRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'DR', ReportFormat::Pdf, 'SRC'), 'MR_HeldRdlc_Pdf_SRC');
    end;

    [Test]
    procedure MR_HeldRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'DR', ReportFormat::Word, 'SRC'), 'MR_HeldRdlc_Word_SRC');
    end;

    [Test]
    procedure MR_HeldRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'DR', ReportFormat::Excel, 'SRC'), 'MR_HeldRdlc_Excel_SRC');
    end;

    [Test]
    procedure MR_HeldRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MR", 'DR', ReportFormat::Html, 'SRC'), 'MR_HeldRdlc_Html_SRC');
    end;

    [Test]
    procedure MR_HeldWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'DW', ReportFormat::Xml, 'SRC'), 'MR_HeldWord_Xml_SRC');
    end;

    [Test]
    procedure MR_HeldWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'DW', ReportFormat::Pdf, 'SRC'), 'MR_HeldWord_Pdf_SRC');
    end;

    [Test]
    procedure MR_HeldWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'DW', ReportFormat::Word, 'SRC'), 'MR_HeldWord_Word_SRC');
    end;

    [Test]
    procedure MR_HeldWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MR", 'DW', ReportFormat::Excel, 'SRC'), 'MR_HeldWord_Excel_SRC');
    end;

    [Test]
    procedure MR_HeldWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'DW', ReportFormat::Html, 'SRC'), 'MR_HeldWord_Html_SRC');
    end;

    [Test]
    procedure MR_HeldExcel_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'DE', ReportFormat::Xml, 'SRC'), 'MR_HeldExcel_Xml_SRC');
    end;

    [Test]
    procedure MR_HeldExcel_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MR", 'DE', ReportFormat::Pdf, 'SRC'), 'MR_HeldExcel_Pdf_SRC');
    end;

    [Test]
    procedure MR_HeldExcel_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MR", 'DE', ReportFormat::Word, 'SRC'), 'MR_HeldExcel_Word_SRC');
    end;

    [Test]
    procedure MR_HeldExcel_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'DE', ReportFormat::Excel, 'SRC'), 'MR_HeldExcel_Excel_SRC');
    end;

    [Test]
    procedure MR_HeldExcel_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MR", 'DE', ReportFormat::Html, 'SRC'), 'MR_HeldExcel_Html_SRC');
    end;

    [Test]
    procedure MR_HeldCustom_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'DC', ReportFormat::Xml, 'SRC'), 'MR_HeldCustom_Xml_SRC');
    end;

    [Test]
    procedure MR_HeldCustom_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'DC', ReportFormat::Pdf, 'SRC'), 'MR_HeldCustom_Pdf_SRC');
    end;

    [Test]
    procedure MR_HeldCustom_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'DC', ReportFormat::Word, 'SRC'), 'MR_HeldCustom_Word_SRC');
    end;

    [Test]
    procedure MR_HeldCustom_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'DC', ReportFormat::Excel, 'SRC'), 'MR_HeldCustom_Excel_SRC');
    end;

    [Test]
    procedure MR_HeldCustom_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'DC', ReportFormat::Html, 'SRC'), 'MR_HeldCustom_Html_SRC');
    end;

    [Test]
    procedure MR_HeldUser_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'U', ReportFormat::Xml, 'SRC'), 'MR_HeldUser_Xml_SRC');
    end;

    [Test]
    procedure MR_HeldUser_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'U', ReportFormat::Pdf, 'SRC'), 'MR_HeldUser_Pdf_SRC');
    end;

    [Test]
    procedure MR_HeldUser_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'U', ReportFormat::Word, 'SRC'), 'MR_HeldUser_Word_SRC');
    end;

    [Test]
    procedure MR_HeldUser_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MR", 'U', ReportFormat::Excel, 'SRC'), 'MR_HeldUser_Excel_SRC');
    end;

    [Test]
    procedure MR_HeldUser_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MR", 'U', ReportFormat::Html, 'SRC'), 'MR_HeldUser_Html_SRC');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_CompanyWord_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'CW'), 'MR_CompanyWord_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_CompanyWord_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'CW'), 'MR_CompanyWord_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_CompanyWord_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:d:ReportUnsupportedFormat', Page('Excel', 'CW'), 'MR_CompanyWord_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_CompanyWord_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'CW'), 'MR_CompanyWord_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_CompanyRdlc_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'CR'), 'MR_CompanyRdlc_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_CompanyRdlc_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'CR'), 'MR_CompanyRdlc_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_CompanyRdlc_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Excel', 'CR'), 'MR_CompanyRdlc_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_CompanyRdlc_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'CR'), 'MR_CompanyRdlc_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_TenantRdlc_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'TR'), 'MR_TenantRdlc_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_TenantRdlc_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'TR'), 'MR_TenantRdlc_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_TenantRdlc_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Excel', 'TR'), 'MR_TenantRdlc_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_TenantRdlc_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'TR'), 'MR_TenantRdlc_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_TenantWord_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'TW'), 'MR_TenantWord_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_TenantWord_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'TW'), 'MR_TenantWord_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_TenantWord_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:d:ReportUnsupportedFormat', Page('Excel', 'TW'), 'MR_TenantWord_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_TenantWord_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'TW'), 'MR_TenantWord_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_TenantExcel_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'TE'), 'MR_TenantExcel_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_TenantExcel_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:d:ReportUnsupportedFormat', Page('Pdf', 'TE'), 'MR_TenantExcel_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_TenantExcel_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Excel', 'TE'), 'MR_TenantExcel_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_TenantExcel_PageWord_FMT()
    begin
        Assert.AreEqual('failed:d:ReportUnsupportedFormat', Page('Word', 'TE'), 'MR_TenantExcel_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_TenantCustom_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'TC'), 'MR_TenantCustom_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_TenantCustom_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'TC'), 'MR_TenantCustom_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_TenantCustom_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Excel', 'TC'), 'MR_TenantCustom_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MR_TenantCustom_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'TC'), 'MR_TenantCustom_PageWord_FMT');
    end;

    local procedure Save(Id: Integer; Selection: Text; Format: ReportFormat; Mode: Text): Text
    var
        Blob: Record "RX Cnt Blob" temporary;
        Design: Codeunit "Design-time Report Selection";
        O: OutStream;
        Ok: Boolean;
        Result: Text;
    begin
        Rxe.Seed(Id, Selection);
        ClearLastError();
        Log.Reset(Mode);
        Blob.Data.CreateOutStream(O);
        Ok := Report.SaveAs(Id, '', Format, O);
        Result := Rxe.Outcome(Ok, Log.Get());
        Design.SetSelectedLayout('');
        exit(Result);
    end;

    local procedure Page(NewRoute: Text; Selection: Text): Text
    begin
        Rxe.Seed(Report::"RXE MR", Selection);
        ClearLastError();
        Log.Reset('FMT');
        Route := NewRoute;
        asserterror begin
            Report.Run(Report::"RXE MR", true);
            Error('NOERR');
        end;
        if GetLastErrorText() = 'NOERR' then
            exit(Rxe.Outcome(true, Log.Get()));
        exit(Rxe.Outcome(false, Log.Get()));
    end;

    [RequestPageHandler]
    procedure HPage(var RequestPage: TestRequestPage "RXE MR")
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
