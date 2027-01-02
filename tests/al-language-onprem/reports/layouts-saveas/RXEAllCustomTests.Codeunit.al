// A report column whose source or AutoFormatExpression raises an error, per layout set and layout selection
// (al-runner 6924). Each test seeds its selection, so a held design-time layout name is there for its one save.
// Measured on the 28 series, minor 5. The log: 's' the column source ran, 'f' the format procedure ran, 'd' the
// request page handler returned.
codeunit 98799 "RXE All Custom Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Rxe: Codeunit "RXE Run";
        Log: Codeunit "RXE Log MC";
        Assert: Codeunit Assert;
        Route: Text;

    [Test]
    procedure MC_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", '', ReportFormat::Xml, 'SRC'), 'MC_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure MC_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", '', ReportFormat::Pdf, 'SRC'), 'MC_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure MC_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", '', ReportFormat::Word, 'SRC'), 'MC_NoSelection_Word_SRC');
    end;

    [Test]
    procedure MC_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", '', ReportFormat::Excel, 'SRC'), 'MC_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure MC_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", '', ReportFormat::Html, 'SRC'), 'MC_NoSelection_Html_SRC');
    end;

    [Test]
    procedure MC_CompanyWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'CW', ReportFormat::Xml, 'SRC'), 'MC_CompanyWord_Xml_SRC');
    end;

    [Test]
    procedure MC_CompanyWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'CW', ReportFormat::Pdf, 'SRC'), 'MC_CompanyWord_Pdf_SRC');
    end;

    [Test]
    procedure MC_CompanyWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'CW', ReportFormat::Word, 'SRC'), 'MC_CompanyWord_Word_SRC');
    end;

    [Test]
    procedure MC_CompanyWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MC", 'CW', ReportFormat::Excel, 'SRC'), 'MC_CompanyWord_Excel_SRC');
    end;

    [Test]
    procedure MC_CompanyWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'CW', ReportFormat::Html, 'SRC'), 'MC_CompanyWord_Html_SRC');
    end;

    [Test]
    procedure MC_CompanyRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'CR', ReportFormat::Xml, 'SRC'), 'MC_CompanyRdlc_Xml_SRC');
    end;

    [Test]
    procedure MC_CompanyRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'CR', ReportFormat::Pdf, 'SRC'), 'MC_CompanyRdlc_Pdf_SRC');
    end;

    [Test]
    procedure MC_CompanyRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'CR', ReportFormat::Word, 'SRC'), 'MC_CompanyRdlc_Word_SRC');
    end;

    [Test]
    procedure MC_CompanyRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'CR', ReportFormat::Excel, 'SRC'), 'MC_CompanyRdlc_Excel_SRC');
    end;

    [Test]
    procedure MC_CompanyRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MC", 'CR', ReportFormat::Html, 'SRC'), 'MC_CompanyRdlc_Html_SRC');
    end;

    [Test]
    procedure MC_TenantRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'TR', ReportFormat::Xml, 'SRC'), 'MC_TenantRdlc_Xml_SRC');
    end;

    [Test]
    procedure MC_TenantRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'TR', ReportFormat::Pdf, 'SRC'), 'MC_TenantRdlc_Pdf_SRC');
    end;

    [Test]
    procedure MC_TenantRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'TR', ReportFormat::Word, 'SRC'), 'MC_TenantRdlc_Word_SRC');
    end;

    [Test]
    procedure MC_TenantRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'TR', ReportFormat::Excel, 'SRC'), 'MC_TenantRdlc_Excel_SRC');
    end;

    [Test]
    procedure MC_TenantRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MC", 'TR', ReportFormat::Html, 'SRC'), 'MC_TenantRdlc_Html_SRC');
    end;

    [Test]
    procedure MC_TenantWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'TW', ReportFormat::Xml, 'SRC'), 'MC_TenantWord_Xml_SRC');
    end;

    [Test]
    procedure MC_TenantWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'TW', ReportFormat::Pdf, 'SRC'), 'MC_TenantWord_Pdf_SRC');
    end;

    [Test]
    procedure MC_TenantWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'TW', ReportFormat::Word, 'SRC'), 'MC_TenantWord_Word_SRC');
    end;

    [Test]
    procedure MC_TenantWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MC", 'TW', ReportFormat::Excel, 'SRC'), 'MC_TenantWord_Excel_SRC');
    end;

    [Test]
    procedure MC_TenantWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'TW', ReportFormat::Html, 'SRC'), 'MC_TenantWord_Html_SRC');
    end;

    [Test]
    procedure MC_TenantExcel_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'TE', ReportFormat::Xml, 'SRC'), 'MC_TenantExcel_Xml_SRC');
    end;

    [Test]
    procedure MC_TenantExcel_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MC", 'TE', ReportFormat::Pdf, 'SRC'), 'MC_TenantExcel_Pdf_SRC');
    end;

    [Test]
    procedure MC_TenantExcel_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MC", 'TE', ReportFormat::Word, 'SRC'), 'MC_TenantExcel_Word_SRC');
    end;

    [Test]
    procedure MC_TenantExcel_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'TE', ReportFormat::Excel, 'SRC'), 'MC_TenantExcel_Excel_SRC');
    end;

    [Test]
    procedure MC_TenantExcel_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MC", 'TE', ReportFormat::Html, 'SRC'), 'MC_TenantExcel_Html_SRC');
    end;

    [Test]
    procedure MC_TenantCustom_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'TC', ReportFormat::Xml, 'SRC'), 'MC_TenantCustom_Xml_SRC');
    end;

    [Test]
    procedure MC_TenantCustom_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'TC', ReportFormat::Pdf, 'SRC'), 'MC_TenantCustom_Pdf_SRC');
    end;

    [Test]
    procedure MC_TenantCustom_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'TC', ReportFormat::Word, 'SRC'), 'MC_TenantCustom_Word_SRC');
    end;

    [Test]
    procedure MC_TenantCustom_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'TC', ReportFormat::Excel, 'SRC'), 'MC_TenantCustom_Excel_SRC');
    end;

    [Test]
    procedure MC_TenantCustom_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'TC', ReportFormat::Html, 'SRC'), 'MC_TenantCustom_Html_SRC');
    end;

    [Test]
    procedure MC_HeldRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'DR', ReportFormat::Xml, 'SRC'), 'MC_HeldRdlc_Xml_SRC');
    end;

    [Test]
    procedure MC_HeldRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'DR', ReportFormat::Pdf, 'SRC'), 'MC_HeldRdlc_Pdf_SRC');
    end;

    [Test]
    procedure MC_HeldRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'DR', ReportFormat::Word, 'SRC'), 'MC_HeldRdlc_Word_SRC');
    end;

    [Test]
    procedure MC_HeldRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'DR', ReportFormat::Excel, 'SRC'), 'MC_HeldRdlc_Excel_SRC');
    end;

    [Test]
    procedure MC_HeldRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MC", 'DR', ReportFormat::Html, 'SRC'), 'MC_HeldRdlc_Html_SRC');
    end;

    [Test]
    procedure MC_HeldWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'DW', ReportFormat::Xml, 'SRC'), 'MC_HeldWord_Xml_SRC');
    end;

    [Test]
    procedure MC_HeldWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'DW', ReportFormat::Pdf, 'SRC'), 'MC_HeldWord_Pdf_SRC');
    end;

    [Test]
    procedure MC_HeldWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'DW', ReportFormat::Word, 'SRC'), 'MC_HeldWord_Word_SRC');
    end;

    [Test]
    procedure MC_HeldWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MC", 'DW', ReportFormat::Excel, 'SRC'), 'MC_HeldWord_Excel_SRC');
    end;

    [Test]
    procedure MC_HeldWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'DW', ReportFormat::Html, 'SRC'), 'MC_HeldWord_Html_SRC');
    end;

    [Test]
    procedure MC_HeldExcel_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'DE', ReportFormat::Xml, 'SRC'), 'MC_HeldExcel_Xml_SRC');
    end;

    [Test]
    procedure MC_HeldExcel_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MC", 'DE', ReportFormat::Pdf, 'SRC'), 'MC_HeldExcel_Pdf_SRC');
    end;

    [Test]
    procedure MC_HeldExcel_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MC", 'DE', ReportFormat::Word, 'SRC'), 'MC_HeldExcel_Word_SRC');
    end;

    [Test]
    procedure MC_HeldExcel_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'DE', ReportFormat::Excel, 'SRC'), 'MC_HeldExcel_Excel_SRC');
    end;

    [Test]
    procedure MC_HeldExcel_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MC", 'DE', ReportFormat::Html, 'SRC'), 'MC_HeldExcel_Html_SRC');
    end;

    [Test]
    procedure MC_HeldCustom_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'DC', ReportFormat::Xml, 'SRC'), 'MC_HeldCustom_Xml_SRC');
    end;

    [Test]
    procedure MC_HeldCustom_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'DC', ReportFormat::Pdf, 'SRC'), 'MC_HeldCustom_Pdf_SRC');
    end;

    [Test]
    procedure MC_HeldCustom_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'DC', ReportFormat::Word, 'SRC'), 'MC_HeldCustom_Word_SRC');
    end;

    [Test]
    procedure MC_HeldCustom_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'DC', ReportFormat::Excel, 'SRC'), 'MC_HeldCustom_Excel_SRC');
    end;

    [Test]
    procedure MC_HeldCustom_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'DC', ReportFormat::Html, 'SRC'), 'MC_HeldCustom_Html_SRC');
    end;

    [Test]
    procedure MC_HeldUser_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'U', ReportFormat::Xml, 'SRC'), 'MC_HeldUser_Xml_SRC');
    end;

    [Test]
    procedure MC_HeldUser_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'U', ReportFormat::Pdf, 'SRC'), 'MC_HeldUser_Pdf_SRC');
    end;

    [Test]
    procedure MC_HeldUser_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'U', ReportFormat::Word, 'SRC'), 'MC_HeldUser_Word_SRC');
    end;

    [Test]
    procedure MC_HeldUser_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MC", 'U', ReportFormat::Excel, 'SRC'), 'MC_HeldUser_Excel_SRC');
    end;

    [Test]
    procedure MC_HeldUser_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'U', ReportFormat::Html, 'SRC'), 'MC_HeldUser_Html_SRC');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_CompanyWord_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'CW'), 'MC_CompanyWord_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_CompanyWord_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'CW'), 'MC_CompanyWord_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_CompanyWord_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:d:ReportUnsupportedFormat', Page('Excel', 'CW'), 'MC_CompanyWord_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_CompanyWord_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'CW'), 'MC_CompanyWord_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_CompanyRdlc_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'CR'), 'MC_CompanyRdlc_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_CompanyRdlc_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'CR'), 'MC_CompanyRdlc_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_CompanyRdlc_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Excel', 'CR'), 'MC_CompanyRdlc_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_CompanyRdlc_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'CR'), 'MC_CompanyRdlc_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_TenantRdlc_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'TR'), 'MC_TenantRdlc_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_TenantRdlc_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'TR'), 'MC_TenantRdlc_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_TenantRdlc_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Excel', 'TR'), 'MC_TenantRdlc_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_TenantRdlc_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'TR'), 'MC_TenantRdlc_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_TenantWord_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'TW'), 'MC_TenantWord_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_TenantWord_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'TW'), 'MC_TenantWord_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_TenantWord_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:d:ReportUnsupportedFormat', Page('Excel', 'TW'), 'MC_TenantWord_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_TenantWord_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'TW'), 'MC_TenantWord_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_TenantExcel_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'TE'), 'MC_TenantExcel_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_TenantExcel_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:d:ReportUnsupportedFormat', Page('Pdf', 'TE'), 'MC_TenantExcel_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_TenantExcel_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Excel', 'TE'), 'MC_TenantExcel_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_TenantExcel_PageWord_FMT()
    begin
        Assert.AreEqual('failed:d:ReportUnsupportedFormat', Page('Word', 'TE'), 'MC_TenantExcel_PageWord_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_TenantCustom_PageXml_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Xml', 'TC'), 'MC_TenantCustom_PageXml_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_TenantCustom_PagePdf_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Pdf', 'TC'), 'MC_TenantCustom_PagePdf_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_TenantCustom_PageExcel_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Excel', 'TC'), 'MC_TenantCustom_PageExcel_FMT');
    end;

    [Test]
    [HandlerFunctions('HPage')]
    procedure MC_TenantCustom_PageWord_FMT()
    begin
        Assert.AreEqual('failed:dsf:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Page('Word', 'TC'), 'MC_TenantCustom_PageWord_FMT');
    end;

    [Test]
    procedure MC_RowCustomWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'XWORD', ReportFormat::Xml, 'SRC'), 'MC_RowCustomWord_Xml_SRC');
    end;

    [Test]
    procedure MC_RowCustomWord_Xml_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE MC", 'XWORD', ReportFormat::Xml, ''), 'MC_RowCustomWord_Xml_Calls');
    end;

    [Test]
    procedure MC_RowCustomWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'XWORD', ReportFormat::Pdf, 'SRC'), 'MC_RowCustomWord_Pdf_SRC');
    end;

    [Test]
    procedure MC_RowCustomWord_Pdf_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE MC", 'XWORD', ReportFormat::Pdf, ''), 'MC_RowCustomWord_Pdf_Calls');
    end;

    [Test]
    procedure MC_RowCustomWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'XWORD', ReportFormat::Word, 'SRC'), 'MC_RowCustomWord_Word_SRC');
    end;

    [Test]
    procedure MC_RowCustomWord_Word_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE MC", 'XWORD', ReportFormat::Word, ''), 'MC_RowCustomWord_Word_Calls');
    end;

    [Test]
    procedure MC_RowCustomWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MC", 'XWORD', ReportFormat::Excel, 'SRC'), 'MC_RowCustomWord_Excel_SRC');
    end;

    [Test]
    procedure MC_RowCustomWord_Excel_Calls()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MC", 'XWORD', ReportFormat::Excel, ''), 'MC_RowCustomWord_Excel_Calls');
    end;

    [Test]
    procedure MC_RowCustomWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'XWORD', ReportFormat::Html, 'SRC'), 'MC_RowCustomWord_Html_SRC');
    end;

    [Test]
    procedure MC_RowCustomWord_Html_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE MC", 'XWORD', ReportFormat::Html, ''), 'MC_RowCustomWord_Html_Calls');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'XRDLC', ReportFormat::Xml, 'SRC'), 'MC_RowCustomRdlc_Xml_SRC');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Xml_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE MC", 'XRDLC', ReportFormat::Xml, ''), 'MC_RowCustomRdlc_Xml_Calls');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'XRDLC', ReportFormat::Pdf, 'SRC'), 'MC_RowCustomRdlc_Pdf_SRC');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Pdf_Calls()
    begin
        Assert.AreEqual('saved:sffsff', Save(Report::"RXE MC", 'XRDLC', ReportFormat::Pdf, ''), 'MC_RowCustomRdlc_Pdf_Calls');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'XRDLC', ReportFormat::Word, 'SRC'), 'MC_RowCustomRdlc_Word_SRC');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Word_Calls()
    begin
        Assert.AreEqual('saved:sffsff', Save(Report::"RXE MC", 'XRDLC', ReportFormat::Word, ''), 'MC_RowCustomRdlc_Word_Calls');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'XRDLC', ReportFormat::Excel, 'SRC'), 'MC_RowCustomRdlc_Excel_SRC');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Excel_Calls()
    begin
        Assert.AreEqual('saved:sffsff', Save(Report::"RXE MC", 'XRDLC', ReportFormat::Excel, ''), 'MC_RowCustomRdlc_Excel_Calls');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MC", 'XRDLC', ReportFormat::Html, 'SRC'), 'MC_RowCustomRdlc_Html_SRC');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Html_Calls()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE MC", 'XRDLC', ReportFormat::Html, ''), 'MC_RowCustomRdlc_Html_Calls');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Xml, 'SRC'), 'MC_RowCustomUnknown_Xml_SRC');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Xml_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Xml, ''), 'MC_RowCustomUnknown_Xml_Calls');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Pdf, 'SRC'), 'MC_RowCustomUnknown_Pdf_SRC');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Pdf_Calls()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Pdf, ''), 'MC_RowCustomUnknown_Pdf_Calls');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Word, 'SRC'), 'MC_RowCustomUnknown_Word_SRC');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Word_Calls()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Word, ''), 'MC_RowCustomUnknown_Word_Calls');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Excel, 'SRC'), 'MC_RowCustomUnknown_Excel_SRC');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Excel_Calls()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Excel, ''), 'MC_RowCustomUnknown_Excel_Calls');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Html, 'SRC'), 'MC_RowCustomUnknown_Html_SRC');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Html_Calls()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Html, ''), 'MC_RowCustomUnknown_Html_Calls');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Xml, 'SRC'), 'MC_RowCustomEmpty_Xml_SRC');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Xml_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Xml, ''), 'MC_RowCustomEmpty_Xml_Calls');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Pdf, 'SRC'), 'MC_RowCustomEmpty_Pdf_SRC');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Pdf_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Pdf, ''), 'MC_RowCustomEmpty_Pdf_Calls');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Word, 'SRC'), 'MC_RowCustomEmpty_Word_SRC');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Word_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Word, ''), 'MC_RowCustomEmpty_Word_Calls');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Excel, 'SRC'), 'MC_RowCustomEmpty_Excel_SRC');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Excel_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Excel, ''), 'MC_RowCustomEmpty_Excel_Calls');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Html, 'SRC'), 'MC_RowCustomEmpty_Html_SRC');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Html_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Html, ''), 'MC_RowCustomEmpty_Html_Calls');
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
        Rxe.Seed(Report::"RXE MC", Selection);
        ClearLastError();
        Log.Reset('FMT');
        Route := NewRoute;
        asserterror begin
            Report.Run(Report::"RXE MC", true);
            Error('NOERR');
        end;
        if GetLastErrorText() = 'NOERR' then
            exit(Rxe.Outcome(true, Log.Get()));
        exit(Rxe.Outcome(false, Log.Get()));
    end;

    [RequestPageHandler]
    procedure HPage(var RequestPage: TestRequestPage "RXE MC")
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
