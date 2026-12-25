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
        Log: Codeunit "RXE Log Single";
        Assert: Codeunit Assert;

    [Test]
    procedure LR_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LR", '', ReportFormat::Xml, 'SRC'), 'LR_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure LR_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LR", '', ReportFormat::Pdf, 'SRC'), 'LR_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure LR_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LR", '', ReportFormat::Word, 'SRC'), 'LR_NoSelection_Word_SRC');
    end;

    [Test]
    procedure LR_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LR", '', ReportFormat::Excel, 'SRC'), 'LR_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure LR_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE LR", '', ReportFormat::Html, 'SRC'), 'LR_NoSelection_Html_SRC');
    end;

    [Test]
    procedure LR_CompanyWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LR", 'CW', ReportFormat::Xml, 'SRC'), 'LR_CompanyWord_Xml_SRC');
    end;

    [Test]
    procedure LR_CompanyWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE LR", 'CW', ReportFormat::Pdf, 'SRC'), 'LR_CompanyWord_Pdf_SRC');
    end;

    [Test]
    procedure LR_CompanyWord_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE LR", 'CW', ReportFormat::Word, 'SRC'), 'LR_CompanyWord_Word_SRC');
    end;

    [Test]
    procedure LR_CompanyWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE LR", 'CW', ReportFormat::Excel, 'SRC'), 'LR_CompanyWord_Excel_SRC');
    end;

    [Test]
    procedure LR_CompanyWord_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE LR", 'CW', ReportFormat::Html, 'SRC'), 'LR_CompanyWord_Html_SRC');
    end;

    [Test]
    procedure LR_CompanyRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LR", 'CR', ReportFormat::Xml, 'SRC'), 'LR_CompanyRdlc_Xml_SRC');
    end;

    [Test]
    procedure LR_CompanyRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LR", 'CR', ReportFormat::Pdf, 'SRC'), 'LR_CompanyRdlc_Pdf_SRC');
    end;

    [Test]
    procedure LR_CompanyRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LR", 'CR', ReportFormat::Word, 'SRC'), 'LR_CompanyRdlc_Word_SRC');
    end;

    [Test]
    procedure LR_CompanyRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LR", 'CR', ReportFormat::Excel, 'SRC'), 'LR_CompanyRdlc_Excel_SRC');
    end;

    [Test]
    procedure LR_CompanyRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE LR", 'CR', ReportFormat::Html, 'SRC'), 'LR_CompanyRdlc_Html_SRC');
    end;

    [Test]
    procedure LW_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LW", '', ReportFormat::Xml, 'SRC'), 'LW_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure LW_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LW", '', ReportFormat::Pdf, 'SRC'), 'LW_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure LW_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LW", '', ReportFormat::Word, 'SRC'), 'LW_NoSelection_Word_SRC');
    end;

    [Test]
    procedure LW_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE LW", '', ReportFormat::Excel, 'SRC'), 'LW_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure LW_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LW", '', ReportFormat::Html, 'SRC'), 'LW_NoSelection_Html_SRC');
    end;

    [Test]
    procedure LW_CompanyWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LW", 'CW', ReportFormat::Xml, 'SRC'), 'LW_CompanyWord_Xml_SRC');
    end;

    [Test]
    procedure LW_CompanyWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LW", 'CW', ReportFormat::Pdf, 'SRC'), 'LW_CompanyWord_Pdf_SRC');
    end;

    [Test]
    procedure LW_CompanyWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LW", 'CW', ReportFormat::Word, 'SRC'), 'LW_CompanyWord_Word_SRC');
    end;

    [Test]
    procedure LW_CompanyWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE LW", 'CW', ReportFormat::Excel, 'SRC'), 'LW_CompanyWord_Excel_SRC');
    end;

    [Test]
    procedure LW_CompanyWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LW", 'CW', ReportFormat::Html, 'SRC'), 'LW_CompanyWord_Html_SRC');
    end;

    [Test]
    procedure LW_CompanyRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LW", 'CR', ReportFormat::Xml, 'SRC'), 'LW_CompanyRdlc_Xml_SRC');
    end;

    [Test]
    procedure LW_CompanyRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE LW", 'CR', ReportFormat::Pdf, 'SRC'), 'LW_CompanyRdlc_Pdf_SRC');
    end;

    [Test]
    procedure LW_CompanyRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE LW", 'CR', ReportFormat::Word, 'SRC'), 'LW_CompanyRdlc_Word_SRC');
    end;

    [Test]
    procedure LW_CompanyRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE LW", 'CR', ReportFormat::Excel, 'SRC'), 'LW_CompanyRdlc_Excel_SRC');
    end;

    [Test]
    procedure LW_CompanyRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE LW", 'CR', ReportFormat::Html, 'SRC'), 'LW_CompanyRdlc_Html_SRC');
    end;

    [Test]
    procedure LE_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LE", '', ReportFormat::Xml, 'SRC'), 'LE_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure LE_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE LE", '', ReportFormat::Pdf, 'SRC'), 'LE_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure LE_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE LE", '', ReportFormat::Word, 'SRC'), 'LE_NoSelection_Word_SRC');
    end;

    [Test]
    procedure LE_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LE", '', ReportFormat::Excel, 'SRC'), 'LE_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure LE_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE LE", '', ReportFormat::Html, 'SRC'), 'LE_NoSelection_Html_SRC');
    end;

    [Test]
    procedure LC_NoSelection_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", '', ReportFormat::Xml, 'SRC'), 'LC_NoSelection_Xml_SRC');
    end;

    [Test]
    procedure LC_NoSelection_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", '', ReportFormat::Pdf, 'SRC'), 'LC_NoSelection_Pdf_SRC');
    end;

    [Test]
    procedure LC_NoSelection_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", '', ReportFormat::Word, 'SRC'), 'LC_NoSelection_Word_SRC');
    end;

    [Test]
    procedure LC_NoSelection_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", '', ReportFormat::Excel, 'SRC'), 'LC_NoSelection_Excel_SRC');
    end;

    [Test]
    procedure LC_NoSelection_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", '', ReportFormat::Html, 'SRC'), 'LC_NoSelection_Html_SRC');
    end;

    [Test]
    procedure LC_RowCustomWord_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", 'XWORD', ReportFormat::Xml, 'SRC'), 'LC_RowCustomWord_Xml_SRC');
    end;

    [Test]
    procedure LC_RowCustomWord_Xml_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE LC", 'XWORD', ReportFormat::Xml, ''), 'LC_RowCustomWord_Xml_Calls');
    end;

    [Test]
    procedure LC_RowCustomWord_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", 'XWORD', ReportFormat::Pdf, 'SRC'), 'LC_RowCustomWord_Pdf_SRC');
    end;

    [Test]
    procedure LC_RowCustomWord_Pdf_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE LC", 'XWORD', ReportFormat::Pdf, ''), 'LC_RowCustomWord_Pdf_Calls');
    end;

    [Test]
    procedure LC_RowCustomWord_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", 'XWORD', ReportFormat::Word, 'SRC'), 'LC_RowCustomWord_Word_SRC');
    end;

    [Test]
    procedure LC_RowCustomWord_Word_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE LC", 'XWORD', ReportFormat::Word, ''), 'LC_RowCustomWord_Word_Calls');
    end;

    [Test]
    procedure LC_RowCustomWord_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE LC", 'XWORD', ReportFormat::Excel, 'SRC'), 'LC_RowCustomWord_Excel_SRC');
    end;

    [Test]
    procedure LC_RowCustomWord_Excel_Calls()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE LC", 'XWORD', ReportFormat::Excel, ''), 'LC_RowCustomWord_Excel_Calls');
    end;

    [Test]
    procedure LC_RowCustomWord_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", 'XWORD', ReportFormat::Html, 'SRC'), 'LC_RowCustomWord_Html_SRC');
    end;

    [Test]
    procedure LC_RowCustomWord_Html_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE LC", 'XWORD', ReportFormat::Html, ''), 'LC_RowCustomWord_Html_Calls');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", 'XRDLC', ReportFormat::Xml, 'SRC'), 'LC_RowCustomRdlc_Xml_SRC');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Xml_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE LC", 'XRDLC', ReportFormat::Xml, ''), 'LC_RowCustomRdlc_Xml_Calls');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", 'XRDLC', ReportFormat::Pdf, 'SRC'), 'LC_RowCustomRdlc_Pdf_SRC');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Pdf_Calls()
    begin
        Assert.AreEqual('saved:sffsff', Save(Report::"RXE LC", 'XRDLC', ReportFormat::Pdf, ''), 'LC_RowCustomRdlc_Pdf_Calls');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", 'XRDLC', ReportFormat::Word, 'SRC'), 'LC_RowCustomRdlc_Word_SRC');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Word_Calls()
    begin
        Assert.AreEqual('saved:sffsff', Save(Report::"RXE LC", 'XRDLC', ReportFormat::Word, ''), 'LC_RowCustomRdlc_Word_Calls');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", 'XRDLC', ReportFormat::Excel, 'SRC'), 'LC_RowCustomRdlc_Excel_SRC');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Excel_Calls()
    begin
        Assert.AreEqual('saved:sffsff', Save(Report::"RXE LC", 'XRDLC', ReportFormat::Excel, ''), 'LC_RowCustomRdlc_Excel_Calls');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE LC", 'XRDLC', ReportFormat::Html, 'SRC'), 'LC_RowCustomRdlc_Html_SRC');
    end;

    [Test]
    procedure LC_RowCustomRdlc_Html_Calls()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat', Save(Report::"RXE LC", 'XRDLC', ReportFormat::Html, ''), 'LC_RowCustomRdlc_Html_Calls');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Xml, 'SRC'), 'LC_RowCustomUnknown_Xml_SRC');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Xml_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Xml, ''), 'LC_RowCustomUnknown_Xml_Calls');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Pdf_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Pdf, 'SRC'), 'LC_RowCustomUnknown_Pdf_SRC');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Pdf_Calls()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Pdf, ''), 'LC_RowCustomUnknown_Pdf_Calls');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Word_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Word, 'SRC'), 'LC_RowCustomUnknown_Word_SRC');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Word_Calls()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Word, ''), 'LC_RowCustomUnknown_Word_Calls');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Excel_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Excel, 'SRC'), 'LC_RowCustomUnknown_Excel_SRC');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Excel_Calls()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Excel, ''), 'LC_RowCustomUnknown_Excel_Calls');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Html_SRC()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Html, 'SRC'), 'LC_RowCustomUnknown_Html_SRC');
    end;

    [Test]
    procedure LC_RowCustomUnknown_Html_Calls()
    begin
        Assert.AreEqual('failed::ReportNoLayout', Save(Report::"RXE LC", 'XUNKNOWN', ReportFormat::Html, ''), 'LC_RowCustomUnknown_Html_Calls');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Xml_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Xml, 'SRC'), 'LC_RowCustomEmpty_Xml_SRC');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Xml_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Xml, ''), 'LC_RowCustomEmpty_Xml_Calls');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Pdf_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Pdf, 'SRC'), 'LC_RowCustomEmpty_Pdf_SRC');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Pdf_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Pdf, ''), 'LC_RowCustomEmpty_Pdf_Calls');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Word_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Word, 'SRC'), 'LC_RowCustomEmpty_Word_SRC');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Word_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Word, ''), 'LC_RowCustomEmpty_Word_Calls');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Excel_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Excel, 'SRC'), 'LC_RowCustomEmpty_Excel_SRC');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Excel_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Excel, ''), 'LC_RowCustomEmpty_Excel_Calls');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Html_SRC()
    begin
        Assert.AreEqual('failed:s:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Html, 'SRC'), 'LC_RowCustomEmpty_Html_SRC');
    end;

    [Test]
    procedure LC_RowCustomEmpty_Html_Calls()
    begin
        Assert.AreEqual('saved:sfsf', Save(Report::"RXE LC", 'XEMPTY', ReportFormat::Html, ''), 'LC_RowCustomEmpty_Html_Calls');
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
}
