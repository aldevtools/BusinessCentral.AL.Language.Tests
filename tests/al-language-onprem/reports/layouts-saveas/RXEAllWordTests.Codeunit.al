// A report column whose source or AutoFormatExpression raises an error, per layout set and layout selection
// (al-runner 6924). Each test seeds its selection, so a held design-time layout name is there for its one save.
// Measured on the 28 series, minor 5. The log: 's' the column source ran, 'f' the format procedure ran, 'd' the
// request page handler returned.
codeunit 98797 "RXE All Word Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Rxe: Codeunit "RXE Run";
        Log: Codeunit "RXE Log MW";
        Assert: Codeunit Assert;
        Route: Text;

    [Test]
    procedure MW_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", '', ReportFormat::Xml, 'SRC'), 'MW_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure MW_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", '', ReportFormat::Pdf, 'SRC'), 'MW_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure MW_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", '', ReportFormat::Word, 'SRC'), 'MW_NoSelection_Word_SRC');
    end;

    [Test]
    procedure MW_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MW", '', ReportFormat::Excel, 'SRC'), 'MW_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure MW_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", '', ReportFormat::Html, 'SRC'), 'MW_NoSelection_Html_SRC');
    end;

    [Test]
    procedure MW_CompanyWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'CW', ReportFormat::Xml, 'SRC'), 'MW_CompanyWord_Xml_SRC');
    end;

    [Test]
    procedure MW_CompanyWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'CW', ReportFormat::Pdf, 'SRC'), 'MW_CompanyWord_Pdf_SRC');
    end;

    [Test]
    procedure MW_CompanyWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'CW', ReportFormat::Word, 'SRC'), 'MW_CompanyWord_Word_SRC');
    end;

    [Test]
    procedure MW_CompanyWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MW", 'CW', ReportFormat::Excel, 'SRC'), 'MW_CompanyWord_Excel_SRC');
    end;

    [Test]
    procedure MW_CompanyWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'CW', ReportFormat::Html, 'SRC'), 'MW_CompanyWord_Html_SRC');
    end;

    [Test]
    procedure MW_CompanyRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'CR', ReportFormat::Xml, 'SRC'), 'MW_CompanyRdlc_Xml_SRC');
    end;

    [Test]
    procedure MW_CompanyRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'CR', ReportFormat::Pdf, 'SRC'), 'MW_CompanyRdlc_Pdf_SRC');
    end;

    [Test]
    procedure MW_CompanyRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'CR', ReportFormat::Word, 'SRC'), 'MW_CompanyRdlc_Word_SRC');
    end;

    [Test]
    procedure MW_CompanyRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'CR', ReportFormat::Excel, 'SRC'), 'MW_CompanyRdlc_Excel_SRC');
    end;

    [Test]
    procedure MW_CompanyRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MW", 'CR', ReportFormat::Html, 'SRC'), 'MW_CompanyRdlc_Html_SRC');
    end;

    [Test]
    procedure MW_TenantRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'TR', ReportFormat::Xml, 'SRC'), 'MW_TenantRdlc_Xml_SRC');
    end;

    [Test]
    procedure MW_TenantRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'TR', ReportFormat::Pdf, 'SRC'), 'MW_TenantRdlc_Pdf_SRC');
    end;

    [Test]
    procedure MW_TenantRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'TR', ReportFormat::Word, 'SRC'), 'MW_TenantRdlc_Word_SRC');
    end;

    [Test]
    procedure MW_TenantRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'TR', ReportFormat::Excel, 'SRC'), 'MW_TenantRdlc_Excel_SRC');
    end;

    [Test]
    procedure MW_TenantRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MW", 'TR', ReportFormat::Html, 'SRC'), 'MW_TenantRdlc_Html_SRC');
    end;

    [Test]
    procedure MW_TenantWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'TW', ReportFormat::Xml, 'SRC'), 'MW_TenantWord_Xml_SRC');
    end;

    [Test]
    procedure MW_TenantWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'TW', ReportFormat::Pdf, 'SRC'), 'MW_TenantWord_Pdf_SRC');
    end;

    [Test]
    procedure MW_TenantWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'TW', ReportFormat::Word, 'SRC'), 'MW_TenantWord_Word_SRC');
    end;

    [Test]
    procedure MW_TenantWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MW", 'TW', ReportFormat::Excel, 'SRC'), 'MW_TenantWord_Excel_SRC');
    end;

    [Test]
    procedure MW_TenantWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'TW', ReportFormat::Html, 'SRC'), 'MW_TenantWord_Html_SRC');
    end;

    [Test]
    procedure MW_TenantExcel_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'TE', ReportFormat::Xml, 'SRC'), 'MW_TenantExcel_Xml_SRC');
    end;

    [Test]
    procedure MW_TenantExcel_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MW", 'TE', ReportFormat::Pdf, 'SRC'), 'MW_TenantExcel_Pdf_SRC');
    end;

    [Test]
    procedure MW_TenantExcel_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MW", 'TE', ReportFormat::Word, 'SRC'), 'MW_TenantExcel_Word_SRC');
    end;

    [Test]
    procedure MW_TenantExcel_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'TE', ReportFormat::Excel, 'SRC'), 'MW_TenantExcel_Excel_SRC');
    end;

    [Test]
    procedure MW_TenantExcel_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MW", 'TE', ReportFormat::Html, 'SRC'), 'MW_TenantExcel_Html_SRC');
    end;

    [Test]
    procedure MW_TenantCustom_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'TC', ReportFormat::Xml, 'SRC'), 'MW_TenantCustom_Xml_SRC');
    end;

    [Test]
    procedure MW_TenantCustom_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'TC', ReportFormat::Pdf, 'SRC'), 'MW_TenantCustom_Pdf_SRC');
    end;

    [Test]
    procedure MW_TenantCustom_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'TC', ReportFormat::Word, 'SRC'), 'MW_TenantCustom_Word_SRC');
    end;

    [Test]
    procedure MW_TenantCustom_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'TC', ReportFormat::Excel, 'SRC'), 'MW_TenantCustom_Excel_SRC');
    end;

    [Test]
    procedure MW_TenantCustom_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'TC', ReportFormat::Html, 'SRC'), 'MW_TenantCustom_Html_SRC');
    end;

    [Test]
    procedure MW_HeldRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'DR', ReportFormat::Xml, 'SRC'), 'MW_HeldRdlc_Xml_SRC');
    end;

    [Test]
    procedure MW_HeldRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'DR', ReportFormat::Pdf, 'SRC'), 'MW_HeldRdlc_Pdf_SRC');
    end;

    [Test]
    procedure MW_HeldRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'DR', ReportFormat::Word, 'SRC'), 'MW_HeldRdlc_Word_SRC');
    end;

    [Test]
    procedure MW_HeldRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'DR', ReportFormat::Excel, 'SRC'), 'MW_HeldRdlc_Excel_SRC');
    end;

    [Test]
    procedure MW_HeldRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MW", 'DR', ReportFormat::Html, 'SRC'), 'MW_HeldRdlc_Html_SRC');
    end;

    [Test]
    procedure MW_HeldWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'DW', ReportFormat::Xml, 'SRC'), 'MW_HeldWord_Xml_SRC');
    end;

    [Test]
    procedure MW_HeldWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'DW', ReportFormat::Pdf, 'SRC'), 'MW_HeldWord_Pdf_SRC');
    end;

    [Test]
    procedure MW_HeldWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'DW', ReportFormat::Word, 'SRC'), 'MW_HeldWord_Word_SRC');
    end;

    [Test]
    procedure MW_HeldWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MW", 'DW', ReportFormat::Excel, 'SRC'), 'MW_HeldWord_Excel_SRC');
    end;

    [Test]
    procedure MW_HeldWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'DW', ReportFormat::Html, 'SRC'), 'MW_HeldWord_Html_SRC');
    end;

    [Test]
    procedure MW_HeldExcel_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'DE', ReportFormat::Xml, 'SRC'), 'MW_HeldExcel_Xml_SRC');
    end;

    [Test]
    procedure MW_HeldExcel_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MW", 'DE', ReportFormat::Pdf, 'SRC'), 'MW_HeldExcel_Pdf_SRC');
    end;

    [Test]
    procedure MW_HeldExcel_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MW", 'DE', ReportFormat::Word, 'SRC'), 'MW_HeldExcel_Word_SRC');
    end;

    [Test]
    procedure MW_HeldExcel_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'DE', ReportFormat::Excel, 'SRC'), 'MW_HeldExcel_Excel_SRC');
    end;

    [Test]
    procedure MW_HeldExcel_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MW", 'DE', ReportFormat::Html, 'SRC'), 'MW_HeldExcel_Html_SRC');
    end;

    [Test]
    procedure MW_HeldCustom_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'DC', ReportFormat::Xml, 'SRC'), 'MW_HeldCustom_Xml_SRC');
    end;

    [Test]
    procedure MW_HeldCustom_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'DC', ReportFormat::Pdf, 'SRC'), 'MW_HeldCustom_Pdf_SRC');
    end;

    [Test]
    procedure MW_HeldCustom_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'DC', ReportFormat::Word, 'SRC'), 'MW_HeldCustom_Word_SRC');
    end;

    [Test]
    procedure MW_HeldCustom_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'DC', ReportFormat::Excel, 'SRC'), 'MW_HeldCustom_Excel_SRC');
    end;

    [Test]
    procedure MW_HeldCustom_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'DC', ReportFormat::Html, 'SRC'), 'MW_HeldCustom_Html_SRC');
    end;

    [Test]
    procedure MW_HeldUser_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'U', ReportFormat::Xml, 'SRC'), 'MW_HeldUser_Xml_SRC');
    end;

    [Test]
    procedure MW_HeldUser_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'U', ReportFormat::Pdf, 'SRC'), 'MW_HeldUser_Pdf_SRC');
    end;

    [Test]
    procedure MW_HeldUser_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'U', ReportFormat::Word, 'SRC'), 'MW_HeldUser_Word_SRC');
    end;

    [Test]
    procedure MW_HeldUser_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MW", 'U', ReportFormat::Excel, 'SRC'), 'MW_HeldUser_Excel_SRC');
    end;

    [Test]
    procedure MW_HeldUser_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MW", 'U', ReportFormat::Html, 'SRC'), 'MW_HeldUser_Html_SRC');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_CompanyWord_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'CW'), 'MW_CompanyWord_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_CompanyWord_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'CW'), 'MW_CompanyWord_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_CompanyWord_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:d:ReportUnsupportedFormat', Page('Excel', 'CW'), 'MW_CompanyWord_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_CompanyWord_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'CW'), 'MW_CompanyWord_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_CompanyRdlc_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'CR'), 'MW_CompanyRdlc_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_CompanyRdlc_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'CR'), 'MW_CompanyRdlc_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_CompanyRdlc_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Excel', 'CR'), 'MW_CompanyRdlc_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_CompanyRdlc_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'CR'), 'MW_CompanyRdlc_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_TenantRdlc_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'TR'), 'MW_TenantRdlc_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_TenantRdlc_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'TR'), 'MW_TenantRdlc_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_TenantRdlc_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Excel', 'TR'), 'MW_TenantRdlc_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_TenantRdlc_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'TR'), 'MW_TenantRdlc_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_TenantWord_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'TW'), 'MW_TenantWord_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_TenantWord_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'TW'), 'MW_TenantWord_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_TenantWord_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:d:ReportUnsupportedFormat', Page('Excel', 'TW'), 'MW_TenantWord_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_TenantWord_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'TW'), 'MW_TenantWord_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_TenantExcel_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'TE'), 'MW_TenantExcel_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_TenantExcel_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:d:ReportUnsupportedFormat', Page('Pdf', 'TE'), 'MW_TenantExcel_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_TenantExcel_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Excel', 'TE'), 'MW_TenantExcel_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_TenantExcel_PageWord_FMT()
    begin
        Assert.AreEqual('failed:d:ReportUnsupportedFormat', Page('Word', 'TE'), 'MW_TenantExcel_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_TenantCustom_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'TC'), 'MW_TenantCustom_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_TenantCustom_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'TC'), 'MW_TenantCustom_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_TenantCustom_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Excel', 'TC'), 'MW_TenantCustom_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MW_TenantCustom_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'TC'), 'MW_TenantCustom_PageWord_FMT');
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
        Rxe.Seed(Report::"RXE MW", Selection);
        ClearLastError();
        Log.Reset('FMT');
        Route := NewRoute;
        asserterror begin
            Report.Run(Report::"RXE MW", true);
            Error('NOERR');
        end;
        if GetLastErrorText() = 'NOERR' then
            exit(Rxe.Outcome(true, Log.Get()));
        exit(Rxe.Outcome(false, Log.Get()));
    end;

    [RequestPageHandler]
    procedure HPage(var RequestPage: TestRequestPage "RXE MW")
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
