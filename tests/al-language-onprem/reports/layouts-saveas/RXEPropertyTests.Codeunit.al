// A report column whose source or AutoFormatExpression raises an error, per layout set and layout selection
// (al-runner 6924). Each test seeds its selection, so a held design-time layout name is there for its one save.
// Measured on the 28 series, minor 5. The log: 's' the column source ran, 'f' the format procedure ran, 'd' the
// request page handler returned.
codeunit 98793 "RXE Property Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Rxe: Codeunit "RXE Run";
        Log: Codeunit "RXE Log Prop";
        Assert: Codeunit Assert;

    [Test]
    procedure RP_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE RP", '', ReportFormat::Xml, 'SRC'), 'RP_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure RP_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE RP", '', ReportFormat::Pdf, 'SRC'), 'RP_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure RP_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE RP", '', ReportFormat::Word, 'SRC'), 'RP_NoSelection_Word_SRC');
    end;

    [Test]
    procedure RP_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE RP", '', ReportFormat::Excel, 'SRC'), 'RP_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure RP_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE RP", '', ReportFormat::Html, 'SRC'), 'RP_NoSelection_Html_SRC');
    end;

    [Test]
    procedure RP_CompanyWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE RP", 'CW', ReportFormat::Xml, 'SRC'), 'RP_CompanyWord_Xml_SRC');
    end;

    [Test]
    procedure RP_CompanyWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE RP", 'CW', ReportFormat::Pdf, 'SRC'), 'RP_CompanyWord_Pdf_SRC');
    end;

    [Test]
    procedure RP_CompanyWord_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE RP", 'CW', ReportFormat::Word, 'SRC'), 'RP_CompanyWord_Word_SRC');
    end;

    [Test]
    procedure RP_CompanyWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE RP", 'CW', ReportFormat::Excel, 'SRC'), 'RP_CompanyWord_Excel_SRC');
    end;

    [Test]
    procedure RP_CompanyWord_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE RP", 'CW', ReportFormat::Html, 'SRC'), 'RP_CompanyWord_Html_SRC');
    end;

    [Test]
    procedure RP_CompanyRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE RP", 'CR', ReportFormat::Xml, 'SRC'), 'RP_CompanyRdlc_Xml_SRC');
    end;

    [Test]
    procedure RP_CompanyRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE RP", 'CR', ReportFormat::Pdf, 'SRC'), 'RP_CompanyRdlc_Pdf_SRC');
    end;

    [Test]
    procedure RP_CompanyRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE RP", 'CR', ReportFormat::Word, 'SRC'), 'RP_CompanyRdlc_Word_SRC');
    end;

    [Test]
    procedure RP_CompanyRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE RP", 'CR', ReportFormat::Excel, 'SRC'), 'RP_CompanyRdlc_Excel_SRC');
    end;

    [Test]
    procedure RP_CompanyRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE RP", 'CR', ReportFormat::Html, 'SRC'), 'RP_CompanyRdlc_Html_SRC');
    end;

    [Test]
    procedure RO_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE RO", '', ReportFormat::Xml, 'SRC'), 'RO_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure RO_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE RO", '', ReportFormat::Pdf, 'SRC'), 'RO_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure RO_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE RO", '', ReportFormat::Word, 'SRC'), 'RO_NoSelection_Word_SRC');
    end;

    [Test]
    procedure RO_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE RO", '', ReportFormat::Excel, 'SRC'), 'RO_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure RO_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE RO", '', ReportFormat::Html, 'SRC'), 'RO_NoSelection_Html_SRC');
    end;

    [Test]
    procedure WP_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE WP", '', ReportFormat::Xml, 'SRC'), 'WP_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure WP_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE WP", '', ReportFormat::Pdf, 'SRC'), 'WP_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure WP_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE WP", '', ReportFormat::Word, 'SRC'), 'WP_NoSelection_Word_SRC');
    end;

    [Test]
    procedure WP_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE WP", '', ReportFormat::Excel, 'SRC'), 'WP_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure WP_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE WP", '', ReportFormat::Html, 'SRC'), 'WP_NoSelection_Html_SRC');
    end;

    [Test]
    procedure WP_CompanyWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE WP", 'CW', ReportFormat::Xml, 'SRC'), 'WP_CompanyWord_Xml_SRC');
    end;

    [Test]
    procedure WP_CompanyWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE WP", 'CW', ReportFormat::Pdf, 'SRC'), 'WP_CompanyWord_Pdf_SRC');
    end;

    [Test]
    procedure WP_CompanyWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE WP", 'CW', ReportFormat::Word, 'SRC'), 'WP_CompanyWord_Word_SRC');
    end;

    [Test]
    procedure WP_CompanyWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE WP", 'CW', ReportFormat::Excel, 'SRC'), 'WP_CompanyWord_Excel_SRC');
    end;

    [Test]
    procedure WP_CompanyWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE WP", 'CW', ReportFormat::Html, 'SRC'), 'WP_CompanyWord_Html_SRC');
    end;

    [Test]
    procedure WP_CompanyRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE WP", 'CR', ReportFormat::Xml, 'SRC'), 'WP_CompanyRdlc_Xml_SRC');
    end;

    [Test]
    procedure WP_CompanyRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE WP", 'CR', ReportFormat::Pdf, 'SRC'), 'WP_CompanyRdlc_Pdf_SRC');
    end;

    [Test]
    procedure WP_CompanyRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE WP", 'CR', ReportFormat::Word, 'SRC'), 'WP_CompanyRdlc_Word_SRC');
    end;

    [Test]
    procedure WP_CompanyRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE WP", 'CR', ReportFormat::Excel, 'SRC'), 'WP_CompanyRdlc_Excel_SRC');
    end;

    [Test]
    procedure WP_CompanyRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE WP", 'CR', ReportFormat::Html, 'SRC'), 'WP_CompanyRdlc_Html_SRC');
    end;

    [Test]
    procedure WO_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE WO", '', ReportFormat::Xml, 'SRC'), 'WO_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure WO_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE WO", '', ReportFormat::Pdf, 'SRC'), 'WO_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure WO_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE WO", '', ReportFormat::Word, 'SRC'), 'WO_NoSelection_Word_SRC');
    end;

    [Test]
    procedure WO_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE WO", '', ReportFormat::Excel, 'SRC'), 'WO_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure WO_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE WO", '', ReportFormat::Html, 'SRC'), 'WO_NoSelection_Html_SRC');
    end;

    [Test]
    procedure BR_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BR", '', ReportFormat::Xml, 'SRC'), 'BR_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure BR_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BR", '', ReportFormat::Pdf, 'SRC'), 'BR_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure BR_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BR", '', ReportFormat::Word, 'SRC'), 'BR_NoSelection_Word_SRC');
    end;

    [Test]
    procedure BR_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BR", '', ReportFormat::Excel, 'SRC'), 'BR_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure BR_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE BR", '', ReportFormat::Html, 'SRC'), 'BR_NoSelection_Html_SRC');
    end;

    [Test]
    procedure BR_CompanyWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BR", 'CW', ReportFormat::Xml, 'SRC'), 'BR_CompanyWord_Xml_SRC');
    end;

    [Test]
    procedure BR_CompanyWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BR", 'CW', ReportFormat::Pdf, 'SRC'), 'BR_CompanyWord_Pdf_SRC');
    end;

    [Test]
    procedure BR_CompanyWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BR", 'CW', ReportFormat::Word, 'SRC'), 'BR_CompanyWord_Word_SRC');
    end;

    [Test]
    procedure BR_CompanyWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE BR", 'CW', ReportFormat::Excel, 'SRC'), 'BR_CompanyWord_Excel_SRC');
    end;

    [Test]
    procedure BR_CompanyWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BR", 'CW', ReportFormat::Html, 'SRC'), 'BR_CompanyWord_Html_SRC');
    end;

    [Test]
    procedure BR_CompanyRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BR", 'CR', ReportFormat::Xml, 'SRC'), 'BR_CompanyRdlc_Xml_SRC');
    end;

    [Test]
    procedure BR_CompanyRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BR", 'CR', ReportFormat::Pdf, 'SRC'), 'BR_CompanyRdlc_Pdf_SRC');
    end;

    [Test]
    procedure BR_CompanyRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BR", 'CR', ReportFormat::Word, 'SRC'), 'BR_CompanyRdlc_Word_SRC');
    end;

    [Test]
    procedure BR_CompanyRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BR", 'CR', ReportFormat::Excel, 'SRC'), 'BR_CompanyRdlc_Excel_SRC');
    end;

    [Test]
    procedure BR_CompanyRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE BR", 'CR', ReportFormat::Html, 'SRC'), 'BR_CompanyRdlc_Html_SRC');
    end;

    [Test]
    procedure BW_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BW", '', ReportFormat::Xml, 'SRC'), 'BW_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure BW_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BW", '', ReportFormat::Pdf, 'SRC'), 'BW_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure BW_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BW", '', ReportFormat::Word, 'SRC'), 'BW_NoSelection_Word_SRC');
    end;

    [Test]
    procedure BW_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE BW", '', ReportFormat::Excel, 'SRC'), 'BW_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure BW_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BW", '', ReportFormat::Html, 'SRC'), 'BW_NoSelection_Html_SRC');
    end;

    [Test]
    procedure BW_CompanyWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BW", 'CW', ReportFormat::Xml, 'SRC'), 'BW_CompanyWord_Xml_SRC');
    end;

    [Test]
    procedure BW_CompanyWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BW", 'CW', ReportFormat::Pdf, 'SRC'), 'BW_CompanyWord_Pdf_SRC');
    end;

    [Test]
    procedure BW_CompanyWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BW", 'CW', ReportFormat::Word, 'SRC'), 'BW_CompanyWord_Word_SRC');
    end;

    [Test]
    procedure BW_CompanyWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE BW", 'CW', ReportFormat::Excel, 'SRC'), 'BW_CompanyWord_Excel_SRC');
    end;

    [Test]
    procedure BW_CompanyWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BW", 'CW', ReportFormat::Html, 'SRC'), 'BW_CompanyWord_Html_SRC');
    end;

    [Test]
    procedure BW_CompanyRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BW", 'CR', ReportFormat::Xml, 'SRC'), 'BW_CompanyRdlc_Xml_SRC');
    end;

    [Test]
    procedure BW_CompanyRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BW", 'CR', ReportFormat::Pdf, 'SRC'), 'BW_CompanyRdlc_Pdf_SRC');
    end;

    [Test]
    procedure BW_CompanyRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BW", 'CR', ReportFormat::Word, 'SRC'), 'BW_CompanyRdlc_Word_SRC');
    end;

    [Test]
    procedure BW_CompanyRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE BW", 'CR', ReportFormat::Excel, 'SRC'), 'BW_CompanyRdlc_Excel_SRC');
    end;

    [Test]
    procedure BW_CompanyRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE BW", 'CR', ReportFormat::Html, 'SRC'), 'BW_CompanyRdlc_Html_SRC');
    end;

    [Test]
    procedure EP_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE EP", '', ReportFormat::Xml, 'SRC'), 'EP_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure EP_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE EP", '', ReportFormat::Pdf, 'SRC'), 'EP_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure EP_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE EP", '', ReportFormat::Word, 'SRC'), 'EP_NoSelection_Word_SRC');
    end;

    [Test]
    procedure EP_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE EP", '', ReportFormat::Excel, 'SRC'), 'EP_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure EP_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE EP", '', ReportFormat::Html, 'SRC'), 'EP_NoSelection_Html_SRC');
    end;

    [Test]
    procedure EP_CompanyWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE EP", 'CW', ReportFormat::Xml, 'SRC'), 'EP_CompanyWord_Xml_SRC');
    end;

    [Test]
    procedure EP_CompanyWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE EP", 'CW', ReportFormat::Pdf, 'SRC'), 'EP_CompanyWord_Pdf_SRC');
    end;

    [Test]
    procedure EP_CompanyWord_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE EP", 'CW', ReportFormat::Word, 'SRC'), 'EP_CompanyWord_Word_SRC');
    end;

    [Test]
    procedure EP_CompanyWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE EP", 'CW', ReportFormat::Excel, 'SRC'), 'EP_CompanyWord_Excel_SRC');
    end;

    [Test]
    procedure EP_CompanyWord_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE EP", 'CW', ReportFormat::Html, 'SRC'), 'EP_CompanyWord_Html_SRC');
    end;

    [Test]
    procedure EP_CompanyRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE EP", 'CR', ReportFormat::Xml, 'SRC'), 'EP_CompanyRdlc_Xml_SRC');
    end;

    [Test]
    procedure EP_CompanyRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE EP", 'CR', ReportFormat::Pdf, 'SRC'), 'EP_CompanyRdlc_Pdf_SRC');
    end;

    [Test]
    procedure EP_CompanyRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE EP", 'CR', ReportFormat::Word, 'SRC'), 'EP_CompanyRdlc_Word_SRC');
    end;

    [Test]
    procedure EP_CompanyRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE EP", 'CR', ReportFormat::Excel, 'SRC'), 'EP_CompanyRdlc_Excel_SRC');
    end;

    [Test]
    procedure EP_CompanyRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE EP", 'CR', ReportFormat::Html, 'SRC'), 'EP_CompanyRdlc_Html_SRC');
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
}
