// A report column whose source or AutoFormatExpression raises an error, per layout set and layout selection
// (al-runner 6924). Each test seeds its selection, so a held design-time layout name is there for its one save.
// Measured on the 28 series, minor 5. The log: 's' the column source ran, 'f' the format procedure ran, 'd' the
// request page handler returned.
codeunit 98800 "RXE Custom Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Run: Codeunit "RXE Run";
        Assert: Codeunit Assert;

    [Test]
    procedure LC_RowCustomWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", 'XWORD', ReportFormat::Xml, 'SRC'), 'LC_RowCustomWord_Xml_SRC');
    end;

    [Test]
    procedure LC_RowCustomWord_Xml_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE LC", 'XWORD', ReportFormat::Xml, ''), 'LC_RowCustomWord_Xml_Calls');
    end;

    [Test]
    procedure LC_RowCustomWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", 'XWORD', ReportFormat::Pdf, 'SRC'), 'LC_RowCustomWord_Pdf_SRC');
    end;

    [Test]
    procedure LC_RowCustomWord_Pdf_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE LC", 'XWORD', ReportFormat::Pdf, ''), 'LC_RowCustomWord_Pdf_Calls');
    end;

    [Test]
    procedure LC_RowCustomWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", 'XWORD', ReportFormat::Word, 'SRC'), 'LC_RowCustomWord_Word_SRC');
    end;

    [Test]
    procedure LC_RowCustomWord_Word_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE LC", 'XWORD', ReportFormat::Word, ''), 'LC_RowCustomWord_Word_Calls');
    end;

    [Test]
    procedure LC_RowCustomWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Run.Save(Report::"RXE LC", 'XWORD', ReportFormat::Excel, 'SRC'), 'LC_RowCustomWord_Excel_SRC');
    end;

    [Test]
    procedure LC_RowCustomWord_Excel_Calls()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Run.Save(Report::"RXE LC", 'XWORD', ReportFormat::Excel, ''), 'LC_RowCustomWord_Excel_Calls');
    end;

    [Test]
    procedure LC_RowCustomWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", 'XWORD', ReportFormat::Html, 'SRC'), 'LC_RowCustomWord_Html_SRC');
    end;

    [Test]
    procedure LC_RowCustomWord_Html_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE LC", 'XWORD', ReportFormat::Html, ''), 'LC_RowCustomWord_Html_Calls');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", 'XRDLC', ReportFormat::Xml, 'SRC'), 'LC_RowCustomRdlc_Xml_SRC');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Xml_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE LC", 'XRDLC', ReportFormat::Xml, ''), 'LC_RowCustomRdlc_Xml_Calls');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", 'XRDLC', ReportFormat::Pdf, 'SRC'), 'LC_RowCustomRdlc_Pdf_SRC');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Pdf_Calls()
    begin
        Assert.AreEqual('saved:sffsff', Run.Save(Report::"RXE LC", 'XRDLC', ReportFormat::Pdf, ''), 'LC_RowCustomRdlc_Pdf_Calls');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", 'XRDLC', ReportFormat::Word, 'SRC'), 'LC_RowCustomRdlc_Word_SRC');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Word_Calls()
    begin
        Assert.AreEqual('saved:sffsff', Run.Save(Report::"RXE LC", 'XRDLC', ReportFormat::Word, ''), 'LC_RowCustomRdlc_Word_Calls');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", 'XRDLC', ReportFormat::Excel, 'SRC'), 'LC_RowCustomRdlc_Excel_SRC');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Excel_Calls()
    begin
        Assert.AreEqual('saved:sffsff', Run.Save(Report::"RXE LC", 'XRDLC', ReportFormat::Excel, ''), 'LC_RowCustomRdlc_Excel_Calls');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Run.Save(Report::"RXE LC", 'XRDLC', ReportFormat::Html, 'SRC'), 'LC_RowCustomRdlc_Html_SRC');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Html_Calls()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Run.Save(Report::"RXE LC", 'XRDLC', ReportFormat::Html, ''), 'LC_RowCustomRdlc_Html_Calls');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Xml, 'SRC'), 'LC_RowCustomUnknown_Xml_SRC');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Xml_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Xml, ''), 'LC_RowCustomUnknown_Xml_Calls');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Pdf, 'SRC'), 'LC_RowCustomUnknown_Pdf_SRC');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Pdf_Calls()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Pdf, ''), 'LC_RowCustomUnknown_Pdf_Calls');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Word, 'SRC'), 'LC_RowCustomUnknown_Word_SRC');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Word_Calls()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Word, ''), 'LC_RowCustomUnknown_Word_Calls');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Excel, 'SRC'), 'LC_RowCustomUnknown_Excel_SRC');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Excel_Calls()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Excel, ''), 'LC_RowCustomUnknown_Excel_Calls');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Html, 'SRC'), 'LC_RowCustomUnknown_Html_SRC');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Html_Calls()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Html, ''), 'LC_RowCustomUnknown_Html_Calls');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Xml, 'SRC'), 'LC_RowCustomEmpty_Xml_SRC');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Xml_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Xml, ''), 'LC_RowCustomEmpty_Xml_Calls');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Pdf, 'SRC'), 'LC_RowCustomEmpty_Pdf_SRC');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Pdf_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Pdf, ''), 'LC_RowCustomEmpty_Pdf_Calls');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Word, 'SRC'), 'LC_RowCustomEmpty_Word_SRC');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Word_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Word, ''), 'LC_RowCustomEmpty_Word_Calls');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Excel, 'SRC'), 'LC_RowCustomEmpty_Excel_SRC');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Excel_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Excel, ''), 'LC_RowCustomEmpty_Excel_Calls');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Html, 'SRC'), 'LC_RowCustomEmpty_Html_SRC');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Html_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Html, ''), 'LC_RowCustomEmpty_Html_Calls');
    end;

    [Test]
    procedure MC_RowCustomWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE MC", 'XWORD', ReportFormat::Xml, 'SRC'), 'MC_RowCustomWord_Xml_SRC');
    end;

    [Test]
    procedure MC_RowCustomWord_Xml_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE MC", 'XWORD', ReportFormat::Xml, ''), 'MC_RowCustomWord_Xml_Calls');
    end;

    [Test]
    procedure MC_RowCustomWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE MC", 'XWORD', ReportFormat::Pdf, 'SRC'), 'MC_RowCustomWord_Pdf_SRC');
    end;

    [Test]
    procedure MC_RowCustomWord_Pdf_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE MC", 'XWORD', ReportFormat::Pdf, ''), 'MC_RowCustomWord_Pdf_Calls');
    end;

    [Test]
    procedure MC_RowCustomWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE MC", 'XWORD', ReportFormat::Word, 'SRC'), 'MC_RowCustomWord_Word_SRC');
    end;

    [Test]
    procedure MC_RowCustomWord_Word_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE MC", 'XWORD', ReportFormat::Word, ''), 'MC_RowCustomWord_Word_Calls');
    end;

    [Test]
    procedure MC_RowCustomWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Run.Save(Report::"RXE MC", 'XWORD', ReportFormat::Excel, 'SRC'), 'MC_RowCustomWord_Excel_SRC');
    end;

    [Test]
    procedure MC_RowCustomWord_Excel_Calls()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Run.Save(Report::"RXE MC", 'XWORD', ReportFormat::Excel, ''), 'MC_RowCustomWord_Excel_Calls');
    end;

    [Test]
    procedure MC_RowCustomWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE MC", 'XWORD', ReportFormat::Html, 'SRC'), 'MC_RowCustomWord_Html_SRC');
    end;

    [Test]
    procedure MC_RowCustomWord_Html_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE MC", 'XWORD', ReportFormat::Html, ''), 'MC_RowCustomWord_Html_Calls');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE MC", 'XRDLC', ReportFormat::Xml, 'SRC'), 'MC_RowCustomRdlc_Xml_SRC');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Xml_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE MC", 'XRDLC', ReportFormat::Xml, ''), 'MC_RowCustomRdlc_Xml_Calls');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE MC", 'XRDLC', ReportFormat::Pdf, 'SRC'), 'MC_RowCustomRdlc_Pdf_SRC');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Pdf_Calls()
    begin
        Assert.AreEqual('saved:sffsff', Run.Save(Report::"RXE MC", 'XRDLC', ReportFormat::Pdf, ''), 'MC_RowCustomRdlc_Pdf_Calls');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE MC", 'XRDLC', ReportFormat::Word, 'SRC'), 'MC_RowCustomRdlc_Word_SRC');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Word_Calls()
    begin
        Assert.AreEqual('saved:sffsff', Run.Save(Report::"RXE MC", 'XRDLC', ReportFormat::Word, ''), 'MC_RowCustomRdlc_Word_Calls');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE MC", 'XRDLC', ReportFormat::Excel, 'SRC'), 'MC_RowCustomRdlc_Excel_SRC');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Excel_Calls()
    begin
        Assert.AreEqual('saved:sffsff', Run.Save(Report::"RXE MC", 'XRDLC', ReportFormat::Excel, ''), 'MC_RowCustomRdlc_Excel_Calls');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Run.Save(Report::"RXE MC", 'XRDLC', ReportFormat::Html, 'SRC'), 'MC_RowCustomRdlc_Html_SRC');
    end;

    [Test]
    procedure MC_RowCustomRdlc_Html_Calls()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Run.Save(Report::"RXE MC", 'XRDLC', ReportFormat::Html, ''), 'MC_RowCustomRdlc_Html_Calls');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Xml, 'SRC'), 'MC_RowCustomUnknown_Xml_SRC');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Xml_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Xml, ''), 'MC_RowCustomUnknown_Xml_Calls');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Pdf, 'SRC'), 'MC_RowCustomUnknown_Pdf_SRC');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Pdf_Calls()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Pdf, ''), 'MC_RowCustomUnknown_Pdf_Calls');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Word, 'SRC'), 'MC_RowCustomUnknown_Word_SRC');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Word_Calls()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Word, ''), 'MC_RowCustomUnknown_Word_Calls');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Excel, 'SRC'), 'MC_RowCustomUnknown_Excel_SRC');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Excel_Calls()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Excel, ''), 'MC_RowCustomUnknown_Excel_Calls');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Html, 'SRC'), 'MC_RowCustomUnknown_Html_SRC');
    end;

    [Test]
    procedure MC_RowCustomUnknown_Html_Calls()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Run.Save(Report::"RXE MC", 'XUNKNOWN', ReportFormat::Html, ''), 'MC_RowCustomUnknown_Html_Calls');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Xml, 'SRC'), 'MC_RowCustomEmpty_Xml_SRC');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Xml_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Xml, ''), 'MC_RowCustomEmpty_Xml_Calls');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Pdf, 'SRC'), 'MC_RowCustomEmpty_Pdf_SRC');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Pdf_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Pdf, ''), 'MC_RowCustomEmpty_Pdf_Calls');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Word, 'SRC'), 'MC_RowCustomEmpty_Word_SRC');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Word_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Word, ''), 'MC_RowCustomEmpty_Word_Calls');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Excel, 'SRC'), 'MC_RowCustomEmpty_Excel_SRC');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Excel_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Excel, ''), 'MC_RowCustomEmpty_Excel_Calls');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Run.Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Html, 'SRC'), 'MC_RowCustomEmpty_Html_SRC');
    end;

    [Test]
    procedure MC_RowCustomEmpty_Html_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Run.Save(Report::"RXE MC", 'XEMPTY', ReportFormat::Html, ''), 'MC_RowCustomEmpty_Html_Calls');
    end;
}
