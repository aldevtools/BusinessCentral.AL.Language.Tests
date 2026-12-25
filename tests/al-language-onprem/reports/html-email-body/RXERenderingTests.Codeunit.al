// A report column whose source or AutoFormatExpression raises an error, per layout set and layout selection
// (al-runner 6924). Each test seeds its selection, so a held design-time layout name is there for its one save.
// Measured on the 28 series, minor 5. The log: 's' the column source ran, 'f' the format procedure ran, 'd' the
// request page handler returned.
codeunit 98794 "RXE Rendering Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Run: Codeunit "RXE Run";
        Assert: Codeunit Assert;

    [Test]
    procedure LR_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LR", '', ReportFormat::Xml, 'SRC'), 'LR_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure LR_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LR", '', ReportFormat::Pdf, 'SRC'), 'LR_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure LR_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LR", '', ReportFormat::Word, 'SRC'), 'LR_NoSelection_Word_SRC');
    end;

    [Test]
    procedure LR_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LR", '', ReportFormat::Excel, 'SRC'), 'LR_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure LR_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Run.Save(Report::"RXE LR", '', ReportFormat::Html, 'SRC'), 'LR_NoSelection_Html_SRC');
    end;

    [Test]
    procedure LR_CompanyWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LR", 'CW', ReportFormat::Xml, 'SRC'), 'LR_CompanyWord_Xml_SRC');
    end;

    [Test]
    procedure LR_CompanyWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE LR", 'CW', ReportFormat::Pdf, 'SRC'), 'LR_CompanyWord_Pdf_SRC');
    end;

    [Test]
    procedure LR_CompanyWord_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE LR", 'CW', ReportFormat::Word, 'SRC'), 'LR_CompanyWord_Word_SRC');
    end;

    [Test]
    procedure LR_CompanyWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE LR", 'CW', ReportFormat::Excel, 'SRC'), 'LR_CompanyWord_Excel_SRC');
    end;

    [Test]
    procedure LR_CompanyWord_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE LR", 'CW', ReportFormat::Html, 'SRC'), 'LR_CompanyWord_Html_SRC');
    end;

    [Test]
    procedure LR_CompanyRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LR", 'CR', ReportFormat::Xml, 'SRC'), 'LR_CompanyRdlc_Xml_SRC');
    end;

    [Test]
    procedure LR_CompanyRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LR", 'CR', ReportFormat::Pdf, 'SRC'), 'LR_CompanyRdlc_Pdf_SRC');
    end;

    [Test]
    procedure LR_CompanyRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LR", 'CR', ReportFormat::Word, 'SRC'), 'LR_CompanyRdlc_Word_SRC');
    end;

    [Test]
    procedure LR_CompanyRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LR", 'CR', ReportFormat::Excel, 'SRC'), 'LR_CompanyRdlc_Excel_SRC');
    end;

    [Test]
    procedure LR_CompanyRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Run.Save(Report::"RXE LR", 'CR', ReportFormat::Html, 'SRC'), 'LR_CompanyRdlc_Html_SRC');
    end;

    [Test]
    procedure LW_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LW", '', ReportFormat::Xml, 'SRC'), 'LW_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure LW_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LW", '', ReportFormat::Pdf, 'SRC'), 'LW_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure LW_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LW", '', ReportFormat::Word, 'SRC'), 'LW_NoSelection_Word_SRC');
    end;

    [Test]
    procedure LW_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Run.Save(Report::"RXE LW", '', ReportFormat::Excel, 'SRC'), 'LW_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure LW_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LW", '', ReportFormat::Html, 'SRC'), 'LW_NoSelection_Html_SRC');
    end;

    [Test]
    procedure LW_CompanyWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LW", 'CW', ReportFormat::Xml, 'SRC'), 'LW_CompanyWord_Xml_SRC');
    end;

    [Test]
    procedure LW_CompanyWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LW", 'CW', ReportFormat::Pdf, 'SRC'), 'LW_CompanyWord_Pdf_SRC');
    end;

    [Test]
    procedure LW_CompanyWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LW", 'CW', ReportFormat::Word, 'SRC'), 'LW_CompanyWord_Word_SRC');
    end;

    [Test]
    procedure LW_CompanyWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Run.Save(Report::"RXE LW", 'CW', ReportFormat::Excel, 'SRC'), 'LW_CompanyWord_Excel_SRC');
    end;

    [Test]
    procedure LW_CompanyWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LW", 'CW', ReportFormat::Html, 'SRC'), 'LW_CompanyWord_Html_SRC');
    end;

    [Test]
    procedure LW_CompanyRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LW", 'CR', ReportFormat::Xml, 'SRC'), 'LW_CompanyRdlc_Xml_SRC');
    end;

    [Test]
    procedure LW_CompanyRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE LW", 'CR', ReportFormat::Pdf, 'SRC'), 'LW_CompanyRdlc_Pdf_SRC');
    end;

    [Test]
    procedure LW_CompanyRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE LW", 'CR', ReportFormat::Word, 'SRC'), 'LW_CompanyRdlc_Word_SRC');
    end;

    [Test]
    procedure LW_CompanyRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE LW", 'CR', ReportFormat::Excel, 'SRC'), 'LW_CompanyRdlc_Excel_SRC');
    end;

    [Test]
    procedure LW_CompanyRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE LW", 'CR', ReportFormat::Html, 'SRC'), 'LW_CompanyRdlc_Html_SRC');
    end;

    [Test]
    procedure LE_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LE", '', ReportFormat::Xml, 'SRC'), 'LE_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure LE_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Run.Save(Report::"RXE LE", '', ReportFormat::Pdf, 'SRC'), 'LE_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure LE_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Run.Save(Report::"RXE LE", '', ReportFormat::Word, 'SRC'), 'LE_NoSelection_Word_SRC');
    end;

    [Test]
    procedure LE_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LE", '', ReportFormat::Excel, 'SRC'), 'LE_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure LE_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Run.Save(Report::"RXE LE", '', ReportFormat::Html, 'SRC'), 'LE_NoSelection_Html_SRC');
    end;

    [Test]
    procedure LC_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", '', ReportFormat::Xml, 'SRC'), 'LC_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure LC_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", '', ReportFormat::Pdf, 'SRC'), 'LC_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure LC_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", '', ReportFormat::Word, 'SRC'), 'LC_NoSelection_Word_SRC');
    end;

    [Test]
    procedure LC_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", '', ReportFormat::Excel, 'SRC'), 'LC_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure LC_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", '', ReportFormat::Html, 'SRC'), 'LC_NoSelection_Html_SRC');
    end;
}
