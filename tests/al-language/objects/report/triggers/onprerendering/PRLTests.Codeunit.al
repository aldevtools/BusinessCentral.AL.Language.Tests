// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: PRLFixtures.al, "Probe Observer"
// Facts: a payload BC cannot read, per layout type and ReportFormat, with and without a reportextension, as a
// statement and with the return value used; which format and layout errors come before any trigger runs.
// Every expected value was observed on a local BC 28.5 service tier with a standalone app.
codeunit 69602 "PRL Layout Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PRL Log";

    [Test]
    procedure LayoutRdlc_Xml()
    begin
        ClearLastError();
        Save('bad stmt', 69600, ReportFormat::Xml, false, 0, '{"Foo":"x"}');
        Save('bad used', 69600, ReportFormat::Xml, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69600, ReportFormat::Xml, false, 0, '');
        Save('none used', 69600, ReportFormat::Xml, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure LayoutRdlc_Pdf()
    begin
        ClearLastError();
        Save('bad stmt', 69600, ReportFormat::Pdf, false, 0, '{"Foo":"x"}');
        Save('bad used', 69600, ReportFormat::Pdf, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69600, ReportFormat::Pdf, false, 0, '');
        Save('none used', 69600, ReportFormat::Pdf, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure LayoutRdlcExt_Xml()
    begin
        ClearLastError();
        Save('bad stmt', 69604, ReportFormat::Xml, false, 1, '{"Foo":"x"}');
        Save('bad used', 69604, ReportFormat::Xml, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69604, ReportFormat::Xml, false, 1, '');
        Save('none used', 69604, ReportFormat::Xml, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure LayoutRdlcExt_Pdf()
    begin
        ClearLastError();
        Save('bad stmt', 69604, ReportFormat::Pdf, false, 1, '{"Foo":"x"}');
        Save('bad used', 69604, ReportFormat::Pdf, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69604, ReportFormat::Pdf, false, 1, '');
        Save('none used', 69604, ReportFormat::Pdf, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure LayoutWord_Xml()
    begin
        ClearLastError();
        Save('bad stmt', 69601, ReportFormat::Xml, false, 0, '{"Foo":"x"}');
        Save('bad used', 69601, ReportFormat::Xml, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69601, ReportFormat::Xml, false, 0, '');
        Save('none used', 69601, ReportFormat::Xml, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure LayoutWord_Pdf()
    begin
        ClearLastError();
        Save('bad stmt', 69601, ReportFormat::Pdf, false, 0, '{"Foo":"x"}');
        Save('bad used', 69601, ReportFormat::Pdf, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69601, ReportFormat::Pdf, false, 0, '');
        Save('none used', 69601, ReportFormat::Pdf, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure LayoutWordExt_Xml()
    begin
        ClearLastError();
        Save('bad stmt', 69605, ReportFormat::Xml, false, 1, '{"Foo":"x"}');
        Save('bad used', 69605, ReportFormat::Xml, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69605, ReportFormat::Xml, false, 1, '');
        Save('none used', 69605, ReportFormat::Xml, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure LayoutWordExt_Pdf()
    begin
        ClearLastError();
        Save('bad stmt', 69605, ReportFormat::Pdf, false, 1, '{"Foo":"x"}');
        Save('bad used', 69605, ReportFormat::Pdf, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69605, ReportFormat::Pdf, false, 1, '');
        Save('none used', 69605, ReportFormat::Pdf, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure LayoutExcel_Xml()
    begin
        ClearLastError();
        Save('bad stmt', 69602, ReportFormat::Xml, false, 0, '{"Foo":"x"}');
        Save('bad used', 69602, ReportFormat::Xml, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69602, ReportFormat::Xml, false, 0, '');
        Save('none used', 69602, ReportFormat::Xml, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure LayoutExcel_Pdf()
    begin
        ClearLastError();
        Save('bad stmt', 69602, ReportFormat::Pdf, false, 0, '{"Foo":"x"}');
        Save('bad used', 69602, ReportFormat::Pdf, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69602, ReportFormat::Pdf, false, 0, '');
        Save('none used', 69602, ReportFormat::Pdf, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=The Pdf output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false data=false text=The Pdf output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised data=false text=The Pdf output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false data=false text=The Pdf output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure LayoutExcelExt_Xml()
    begin
        ClearLastError();
        Save('bad stmt', 69606, ReportFormat::Xml, false, 1, '{"Foo":"x"}');
        Save('bad used', 69606, ReportFormat::Xml, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69606, ReportFormat::Xml, false, 1, '');
        Save('none used', 69606, ReportFormat::Xml, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure LayoutExcelExt_Pdf()
    begin
        ClearLastError();
        Save('bad stmt', 69606, ReportFormat::Pdf, false, 1, '{"Foo":"x"}');
        Save('bad used', 69606, ReportFormat::Pdf, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69606, ReportFormat::Pdf, false, 1, '');
        Save('none used', 69606, ReportFormat::Pdf, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=The Pdf output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false data=false text=The Pdf output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised data=false text=The Pdf output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false data=false text=The Pdf output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure LayoutNone_Xml()
    begin
        ClearLastError();
        Save('bad stmt', 69603, ReportFormat::Xml, false, 0, '{"Foo":"x"}');
        Save('bad used', 69603, ReportFormat::Xml, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69603, ReportFormat::Xml, false, 0, '');
        Save('none used', 69603, ReportFormat::Xml, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure LayoutNone_Pdf()
    begin
        ClearLastError();
        Save('bad stmt', 69603, ReportFormat::Pdf, false, 0, '{"Foo":"x"}');
        Save('bad used', 69603, ReportFormat::Pdf, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69603, ReportFormat::Pdf, false, 0, '');
        Save('none used', 69603, ReportFormat::Pdf, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=Report 69603 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('bad used', 'returned false data=false text=Report 69603 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none stmt', 'raised data=false text=Report 69603 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none used', 'returned false data=false text=Report 69603 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    [Test]
    procedure LayoutNoneExt_Xml()
    begin
        ClearLastError();
        Save('bad stmt', 69607, ReportFormat::Xml, false, 1, '{"Foo":"x"}');
        Save('bad used', 69607, ReportFormat::Xml, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69607, ReportFormat::Xml, false, 1, '');
        Save('none used', 69607, ReportFormat::Xml, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure LayoutNoneExt_Pdf()
    begin
        ClearLastError();
        Save('bad stmt', 69607, ReportFormat::Pdf, false, 1, '{"Foo":"x"}');
        Save('bad used', 69607, ReportFormat::Pdf, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69607, ReportFormat::Pdf, false, 1, '');
        Save('none used', 69607, ReportFormat::Pdf, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=Report 69607 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('bad used', 'returned false data=false text=Report 69607 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none stmt', 'raised data=false text=Report 69607 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none used', 'returned false data=false text=Report 69607 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRdlc_Excel()
    begin
        ClearLastError();
        Save('bad stmt', 69600, ReportFormat::Excel, false, 0, '{"Foo":"x"}');
        Save('bad used', 69600, ReportFormat::Excel, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69600, ReportFormat::Excel, false, 0, '');
        Save('none used', 69600, ReportFormat::Excel, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRdlc_Word()
    begin
        ClearLastError();
        Save('bad stmt', 69600, ReportFormat::Word, false, 0, '{"Foo":"x"}');
        Save('bad used', 69600, ReportFormat::Word, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69600, ReportFormat::Word, false, 0, '');
        Save('none used', 69600, ReportFormat::Word, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRdlc_Html()
    begin
        ClearLastError();
        Save('bad stmt', 69600, ReportFormat::Html, false, 0, '{"Foo":"x"}');
        Save('bad used', 69600, ReportFormat::Html, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69600, ReportFormat::Html, false, 0, '');
        Save('none used', 69600, ReportFormat::Html, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false data=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised data=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false data=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRdlcExt_Excel()
    begin
        ClearLastError();
        Save('bad stmt', 69604, ReportFormat::Excel, false, 1, '{"Foo":"x"}');
        Save('bad used', 69604, ReportFormat::Excel, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69604, ReportFormat::Excel, false, 1, '');
        Save('none used', 69604, ReportFormat::Excel, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRdlcExt_Word()
    begin
        ClearLastError();
        Save('bad stmt', 69604, ReportFormat::Word, false, 1, '{"Foo":"x"}');
        Save('bad used', 69604, ReportFormat::Word, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69604, ReportFormat::Word, false, 1, '');
        Save('none used', 69604, ReportFormat::Word, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRdlcExt_Html()
    begin
        ClearLastError();
        Save('bad stmt', 69604, ReportFormat::Html, false, 1, '{"Foo":"x"}');
        Save('bad used', 69604, ReportFormat::Html, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69604, ReportFormat::Html, false, 1, '');
        Save('none used', 69604, ReportFormat::Html, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false data=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised data=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false data=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure FormatWord_Excel()
    begin
        ClearLastError();
        Save('bad stmt', 69601, ReportFormat::Excel, false, 0, '{"Foo":"x"}');
        Save('bad used', 69601, ReportFormat::Excel, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69601, ReportFormat::Excel, false, 0, '');
        Save('none used', 69601, ReportFormat::Excel, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=The Excel output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false data=false text=The Excel output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised data=false text=The Excel output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false data=false text=The Excel output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure FormatWord_Word()
    begin
        ClearLastError();
        Save('bad stmt', 69601, ReportFormat::Word, false, 0, '{"Foo":"x"}');
        Save('bad used', 69601, ReportFormat::Word, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69601, ReportFormat::Word, false, 0, '');
        Save('none used', 69601, ReportFormat::Word, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FormatWord_Html()
    begin
        ClearLastError();
        Save('bad stmt', 69601, ReportFormat::Html, false, 0, '{"Foo":"x"}');
        Save('bad used', 69601, ReportFormat::Html, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69601, ReportFormat::Html, false, 0, '');
        Save('none used', 69601, ReportFormat::Html, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FormatWordExt_Excel()
    begin
        ClearLastError();
        Save('bad stmt', 69605, ReportFormat::Excel, false, 1, '{"Foo":"x"}');
        Save('bad used', 69605, ReportFormat::Excel, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69605, ReportFormat::Excel, false, 1, '');
        Save('none used', 69605, ReportFormat::Excel, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=The Excel output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false data=false text=The Excel output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised data=false text=The Excel output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false data=false text=The Excel output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure FormatWordExt_Word()
    begin
        ClearLastError();
        Save('bad stmt', 69605, ReportFormat::Word, false, 1, '{"Foo":"x"}');
        Save('bad used', 69605, ReportFormat::Word, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69605, ReportFormat::Word, false, 1, '');
        Save('none used', 69605, ReportFormat::Word, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FormatWordExt_Html()
    begin
        ClearLastError();
        Save('bad stmt', 69605, ReportFormat::Html, false, 1, '{"Foo":"x"}');
        Save('bad used', 69605, ReportFormat::Html, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69605, ReportFormat::Html, false, 1, '');
        Save('none used', 69605, ReportFormat::Html, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FormatExcel_Excel()
    begin
        ClearLastError();
        Save('bad stmt', 69602, ReportFormat::Excel, false, 0, '{"Foo":"x"}');
        Save('bad used', 69602, ReportFormat::Excel, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69602, ReportFormat::Excel, false, 0, '');
        Save('none used', 69602, ReportFormat::Excel, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FormatExcel_Word()
    begin
        ClearLastError();
        Save('bad stmt', 69602, ReportFormat::Word, false, 0, '{"Foo":"x"}');
        Save('bad used', 69602, ReportFormat::Word, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69602, ReportFormat::Word, false, 0, '');
        Save('none used', 69602, ReportFormat::Word, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=The Word output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false data=false text=The Word output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised data=false text=The Word output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false data=false text=The Word output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure FormatExcel_Html()
    begin
        ClearLastError();
        Save('bad stmt', 69602, ReportFormat::Html, false, 0, '{"Foo":"x"}');
        Save('bad used', 69602, ReportFormat::Html, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69602, ReportFormat::Html, false, 0, '');
        Save('none used', 69602, ReportFormat::Html, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false data=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised data=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false data=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure FormatExcelExt_Excel()
    begin
        ClearLastError();
        Save('bad stmt', 69606, ReportFormat::Excel, false, 1, '{"Foo":"x"}');
        Save('bad used', 69606, ReportFormat::Excel, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69606, ReportFormat::Excel, false, 1, '');
        Save('none used', 69606, ReportFormat::Excel, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('bad used', 'returned false data=false text=Unable to deserialize report rendering payload. code=ReportRendering:Json log=pre;r0;r1;');
        Observer.Expect('none stmt', 'done data=true text= code= log=pre;r0;r1;post;');
        Observer.Expect('none used', 'returned true data=true text= code= log=pre;r0;r1;post;');
        Observer.Verify();
    end;

    [Test]
    procedure FormatExcelExt_Word()
    begin
        ClearLastError();
        Save('bad stmt', 69606, ReportFormat::Word, false, 1, '{"Foo":"x"}');
        Save('bad used', 69606, ReportFormat::Word, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69606, ReportFormat::Word, false, 1, '');
        Save('none used', 69606, ReportFormat::Word, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=The Word output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false data=false text=The Word output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised data=false text=The Word output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false data=false text=The Word output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure FormatExcelExt_Html()
    begin
        ClearLastError();
        Save('bad stmt', 69606, ReportFormat::Html, false, 1, '{"Foo":"x"}');
        Save('bad used', 69606, ReportFormat::Html, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69606, ReportFormat::Html, false, 1, '');
        Save('none used', 69606, ReportFormat::Html, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('bad used', 'returned false data=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none stmt', 'raised data=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Expect('none used', 'returned false data=false text=The Html output format is not supported by the current report layout format. code=ReportUnsupportedFormat log=');
        Observer.Verify();
    end;

    [Test]
    procedure FormatNone_Excel()
    begin
        ClearLastError();
        Save('bad stmt', 69603, ReportFormat::Excel, false, 0, '{"Foo":"x"}');
        Save('bad used', 69603, ReportFormat::Excel, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69603, ReportFormat::Excel, false, 0, '');
        Save('none used', 69603, ReportFormat::Excel, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=Report 69603 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('bad used', 'returned false data=false text=Report 69603 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none stmt', 'raised data=false text=Report 69603 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none used', 'returned false data=false text=Report 69603 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    [Test]
    procedure FormatNone_Word()
    begin
        ClearLastError();
        Save('bad stmt', 69603, ReportFormat::Word, false, 0, '{"Foo":"x"}');
        Save('bad used', 69603, ReportFormat::Word, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69603, ReportFormat::Word, false, 0, '');
        Save('none used', 69603, ReportFormat::Word, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=Report 69603 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('bad used', 'returned false data=false text=Report 69603 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none stmt', 'raised data=false text=Report 69603 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none used', 'returned false data=false text=Report 69603 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    [Test]
    procedure FormatNone_Html()
    begin
        ClearLastError();
        Save('bad stmt', 69603, ReportFormat::Html, false, 0, '{"Foo":"x"}');
        Save('bad used', 69603, ReportFormat::Html, true, 0, '{"Foo":"x"}');
        Save('none stmt', 69603, ReportFormat::Html, false, 0, '');
        Save('none used', 69603, ReportFormat::Html, true, 0, '');
        Observer.Expect('bad stmt', 'raised data=false text=Report 69603 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('bad used', 'returned false data=false text=Report 69603 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none stmt', 'raised data=false text=Report 69603 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none used', 'returned false data=false text=Report 69603 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    [Test]
    procedure FormatNoneExt_Excel()
    begin
        ClearLastError();
        Save('bad stmt', 69607, ReportFormat::Excel, false, 1, '{"Foo":"x"}');
        Save('bad used', 69607, ReportFormat::Excel, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69607, ReportFormat::Excel, false, 1, '');
        Save('none used', 69607, ReportFormat::Excel, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=Report 69607 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('bad used', 'returned false data=false text=Report 69607 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none stmt', 'raised data=false text=Report 69607 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none used', 'returned false data=false text=Report 69607 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    [Test]
    procedure FormatNoneExt_Word()
    begin
        ClearLastError();
        Save('bad stmt', 69607, ReportFormat::Word, false, 1, '{"Foo":"x"}');
        Save('bad used', 69607, ReportFormat::Word, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69607, ReportFormat::Word, false, 1, '');
        Save('none used', 69607, ReportFormat::Word, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=Report 69607 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('bad used', 'returned false data=false text=Report 69607 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none stmt', 'raised data=false text=Report 69607 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none used', 'returned false data=false text=Report 69607 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    [Test]
    procedure FormatNoneExt_Html()
    begin
        ClearLastError();
        Save('bad stmt', 69607, ReportFormat::Html, false, 1, '{"Foo":"x"}');
        Save('bad used', 69607, ReportFormat::Html, true, 1, '{"Foo":"x"}');
        Save('none stmt', 69607, ReportFormat::Html, false, 1, '');
        Save('none used', 69607, ReportFormat::Html, true, 1, '');
        Observer.Expect('bad stmt', 'raised data=false text=Report 69607 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('bad used', 'returned false data=false text=Report 69607 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none stmt', 'raised data=false text=Report 69607 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Expect('none used', 'returned false data=false text=Report 69607 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom. code=ReportNoLayout log=');
        Observer.Verify();
    end;

    local procedure Save(Name: Text; ReportId: Integer; Fmt: ReportFormat; Used: Boolean; Writer: Integer; Json: Text)
    var
        Answer: Text;
    begin
        Log.Init();
        Log.SetPayload(Writer, Json);
        Answer := Invoke(ReportId, Fmt, Used);
        Observer.Observe(Name, Answer + ' log=' + Log.Take());
    end;

    local procedure Invoke(ReportId: Integer; Fmt: ReportFormat; Used: Boolean): Text
    var
        Blob: Codeunit System.Utilities."Temp Blob";
        Out: OutStream;
        Answer: Text;
        Returned: Boolean;
    begin
        ClearLastError();
        Commit();
        Blob.CreateOutStream(Out);
        if Used then begin
            if TryUsed(ReportId, Fmt, Out, Returned) then
                Answer := 'returned ' + Format(Returned, 0, 9)
            else
                Answer := 'raised';
        end else
            if TryStatement(ReportId, Fmt, Out) then
                Answer := 'done'
            else
                Answer := 'raised';
        Answer += ' data=' + Format(Blob.HasValue(), 0, 9) + ' text=' + GetLastErrorText() + ' code=' + GetLastErrorCode();
        ClearLastError();
        exit(Answer);
    end;

    [TryFunction]
    local procedure TryStatement(ReportId: Integer; Fmt: ReportFormat; var Out: OutStream)
    begin
        Report.SaveAs(ReportId, '', Fmt, Out);
    end;

    [TryFunction]
    local procedure TryUsed(ReportId: Integer; Fmt: ReportFormat; var Out: OutStream; var Returned: Boolean)
    begin
        Returned := Report.SaveAs(ReportId, '', Fmt, Out);
    end;
}
