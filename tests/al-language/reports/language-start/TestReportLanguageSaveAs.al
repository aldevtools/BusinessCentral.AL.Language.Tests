// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-language-method
// Scope: in-scope
// Fixtures used: local log codeunit 53843, reports 53840 (Word layout), 53841 (Excel layout), 53842 (FormatRegion de-CH)
// local object: the reports and their log belong to this topic only.
// Facts, session language 1033, what a report runs in when OnInitReport sets CurrReport.Language:
//   SaveAs Xml: the triggers and the dataset (language attribute and CurrReport.Language column) use it.
//   A later CurrReport.Language in OnPreReport changes only the variable's Language property. With no value set in
//   OnInitReport, the OnPreReport value is used by the triggers and the dataset.
//   A value the caller writes to the report variable before the start replaces the OnInitReport value.
//   GlobalLanguage stays 1033. Decimal and date text follow the session region or FormatRegion, not the language.
//   A global report variable of a test codeunit keeps the language into the next test.
// Log entries: "I", "P", "D" are OnInitReport, OnPreReport and OnAfterGetRecord as
// <CurrReport.Language>/<GlobalLanguage()>:<decimal>|<date>|<Boolean>; "b" is the variable's Language read before the
// start, "RL" after it; "c" is the caller. "@Y" = ":1,234.5|03/05/24|Yes", "@J" = the same with "Ja",
// "@C" = the decimal and date in region de-CH with "Yes".
// Not measured: other session languages; Print; an assignment in OnAfterGetRecord; an OnPreReport assignment other
// than 1031 and 1033; a caller value other than 1031 and 1033; a report with a hand-made layout; the content of the
// Word, Excel, Html and Pdf output.

codeunit 53843 "LT RSA Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        InitLanguage: Integer;
        PreLanguage: Integer;

    procedure Reset()
    begin
        Entries := '';
        Setup(0, 0);
    end;

    procedure Setup(NewInitLanguage: Integer; NewPreLanguage: Integer)
    begin
        InitLanguage := NewInitLanguage;
        PreLanguage := NewPreLanguage;
    end;

    procedure GetInitLanguage(): Integer
    begin
        exit(InitLanguage);
    end;

    procedure GetPreLanguage(): Integer
    begin
        exit(PreLanguage);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Note(Step: Text; CurrentLanguage: Integer)
    begin
        Add(Step + Format(CurrentLanguage) + '/' + Format(GlobalLanguage()) + ':' + Values());
    end;

    procedure Caller()
    begin
        Add('c=' + Format(GlobalLanguage()) + ':' + Values());
    end;

    procedure Values(): Text
    begin
        exit(Format(1234.5) + '|' + Format(DMY2Date(5, 3, 2024)) + '|' + Format(true));
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;
}

report 53840 "LT RSA Word"
{
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/language-start/LtRsaWord.docx';

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));

            column(Dec; DecValue) { }
            column(Dt; DateValue) { }
            column(Bo; BoolValue) { }
            column(Fm; Formatted) { }
            column(Lg; CurrReport.Language) { }

            trigger OnAfterGetRecord()
            begin
                DecValue := 1234.5;
                DateValue := DMY2Date(5, 3, 2024);
                BoolValue := true;
                Formatted := Log.Values();
                Log.Note('D', CurrReport.Language);
            end;
        }
    }

    trigger OnInitReport()
    begin
        if Log.GetInitLanguage() <> 0 then
            CurrReport.Language := Log.GetInitLanguage();
        Log.Note('I', CurrReport.Language);
    end;

    trigger OnPreReport()
    begin
        if Log.GetPreLanguage() <> 0 then
            CurrReport.Language := Log.GetPreLanguage();
        Log.Note('P', CurrReport.Language);
    end;

    var
        Log: Codeunit "LT RSA Log";
        DecValue: Decimal;
        DateValue: Date;
        BoolValue: Boolean;
        Formatted: Text;
}

report 53841 "LT RSA Excel"
{
    UseRequestPage = false;
    DefaultLayout = Excel;
    ExcelLayout = './reports/language-start/LtRsaExcel.xlsx';

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));

            column(Dec; DecValue) { }
            column(Dt; DateValue) { }
            column(Bo; BoolValue) { }
            column(Fm; Formatted) { }
            column(Lg; CurrReport.Language) { }

            trigger OnAfterGetRecord()
            begin
                DecValue := 1234.5;
                DateValue := DMY2Date(5, 3, 2024);
                BoolValue := true;
                Formatted := Log.Values();
                Log.Note('D', CurrReport.Language);
            end;
        }
    }

    trigger OnInitReport()
    begin
        if Log.GetInitLanguage() <> 0 then
            CurrReport.Language := Log.GetInitLanguage();
        Log.Note('I', CurrReport.Language);
    end;

    trigger OnPreReport()
    begin
        if Log.GetPreLanguage() <> 0 then
            CurrReport.Language := Log.GetPreLanguage();
        Log.Note('P', CurrReport.Language);
    end;

    var
        Log: Codeunit "LT RSA Log";
        DecValue: Decimal;
        DateValue: Date;
        BoolValue: Boolean;
        Formatted: Text;
}

report 53842 "LT RSA Region"
{
    UseRequestPage = false;
    FormatRegion = 'de-CH';
    DefaultLayout = Word;
    WordLayout = './reports/language-start/LtRsaRegion.docx';

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));

            column(Dec; DecValue) { }
            column(Dt; DateValue) { }
            column(Bo; BoolValue) { }
            column(Fm; Formatted) { }
            column(Lg; CurrReport.Language) { }

            trigger OnAfterGetRecord()
            begin
                DecValue := 1234.5;
                DateValue := DMY2Date(5, 3, 2024);
                BoolValue := true;
                Formatted := Log.Values();
                Log.Note('D', CurrReport.Language);
            end;
        }
    }

    trigger OnInitReport()
    begin
        if Log.GetInitLanguage() <> 0 then
            CurrReport.Language := Log.GetInitLanguage();
        Log.Note('I', CurrReport.Language);
    end;

    trigger OnPreReport()
    begin
        if Log.GetPreLanguage() <> 0 then
            CurrReport.Language := Log.GetPreLanguage();
        Log.Note('P', CurrReport.Language);
    end;

    var
        Log: Codeunit "LT RSA Log";
        DecValue: Decimal;
        DateValue: Date;
        BoolValue: Boolean;
        Formatted: Text;
}

codeunit 53844 "Test Report SaveAs Language"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT RSA Log";
        // Kept from GlobalVariable_ReadInOneTest to GlobalVariable_ReadInOneTest_SaveAsXmlInNext.
        KeptReport: Report "LT RSA Word";

    [Test]
    procedure SaveAsXml_InitLanguage1031_DatasetInIt()
    var
        Rpt: Report "LT RSA Word";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1031, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        Finish(Rpt.Language);
        AssertLog('I1031/1033@J;P1031/1033@J;D1031/1033@J;RL=1031;c=1033@Y;');
        AssertDataset('language=de-DE;formatRegion=en-US;Dec=1234.5;Dt=3/5/2024;Bo=True;Fm=1,234.5|03/05/24|Ja;Lg=1031;', TempBlob);
    end;

    [Test]
    procedure SaveAsXml_InitLanguage2057_DatasetInIt()
    var
        Rpt: Report "LT RSA Word";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(2057, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        Finish(Rpt.Language);
        AssertLog('I2057/1033@Y;P2057/1033@Y;D2057/1033@Y;RL=2057;c=1033@Y;');
        AssertDataset('language=en-GB;formatRegion=en-US;Dec=1234.5;Dt=3/5/2024;Bo=True;Fm=1,234.5|03/05/24|Yes;Lg=2057;', TempBlob);
    end;

    [Test]
    procedure SaveAsXml_InitLanguage3079_DatasetInIt()
    var
        Rpt: Report "LT RSA Word";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(3079, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        Finish(Rpt.Language);
        AssertLog('I3079/1033@J;P3079/1033@J;D3079/1033@J;RL=3079;c=1033@Y;');
        AssertDataset('language=de-AT;formatRegion=en-US;Dec=1234.5;Dt=3/5/2024;Bo=True;Fm=1,234.5|03/05/24|Ja;Lg=3079;', TempBlob);
    end;

    [Test]
    procedure SaveAsXml_Static_InitLanguage2057()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(2057, 0);
        TempBlob.CreateOutStream(OutS);
        Report.SaveAs(Report::"LT RSA Word", '', ReportFormat::Xml, OutS);
        Log.Caller();
        GlobalLanguage(1033);
        AssertLog('I2057/1033@Y;P2057/1033@Y;D2057/1033@Y;c=1033@Y;');
        AssertDataset('language=en-GB;formatRegion=en-US;Dec=1234.5;Dt=3/5/2024;Bo=True;Fm=1,234.5|03/05/24|Yes;Lg=2057;', TempBlob);
    end;

    [Test]
    procedure SaveAsXml_Init1031_PreReport1033_KeepsInit()
    var
        Rpt: Report "LT RSA Word";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1031, 1033);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        Finish(Rpt.Language);
        AssertLog('I1031/1033@J;P1031/1033@J;D1031/1033@J;RL=1033;c=1033@Y;');
        AssertDataset('language=de-DE;formatRegion=en-US;Dec=1234.5;Dt=3/5/2024;Bo=True;Fm=1,234.5|03/05/24|Ja;Lg=1031;', TempBlob);
    end;

    [Test]
    procedure SaveAsXml_Init2057_PreReport1031_KeepsInit_LanguageReads1031()
    var
        Rpt: Report "LT RSA Word";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(2057, 1031);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        Finish(Rpt.Language);
        AssertLog('I2057/1033@Y;P2057/1033@Y;D2057/1033@Y;RL=1031;c=1033@Y;');
        AssertDataset('language=en-GB;formatRegion=en-US;Dec=1234.5;Dt=3/5/2024;Bo=True;Fm=1,234.5|03/05/24|Yes;Lg=2057;', TempBlob);
    end;

    [Test]
    procedure SaveAsXml_NoInit_PreReport1031_DatasetInIt()
    var
        Rpt: Report "LT RSA Word";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(0, 1031);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        Finish(Rpt.Language);
        AssertLog('I1033/1033@Y;P1031/1033@J;D1031/1033@J;RL=1031;c=1033@Y;');
        AssertDataset('language=de-DE;formatRegion=en-US;Dec=1234.5;Dt=3/5/2024;Bo=True;Fm=1,234.5|03/05/24|Ja;Lg=1031;', TempBlob);
    end;

    [Test]
    procedure SaveAsXml_Init2057_Caller1031_Wins()
    var
        Rpt: Report "LT RSA Word";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(2057, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.Language := 1031;
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        Finish(Rpt.Language);
        AssertLog('I2057/1033@Y;P1031/1033@J;D1031/1033@J;RL=1031;c=1033@Y;');
        AssertDataset('language=de-DE;formatRegion=en-US;Dec=1234.5;Dt=3/5/2024;Bo=True;Fm=1,234.5|03/05/24|Ja;Lg=1031;', TempBlob);
    end;

    [Test]
    procedure SaveAsXml_Init2057_FormatRegion()
    var
        Rpt: Report "LT RSA Region";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(2057, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        Finish(Rpt.Language);
        AssertLog('I2057/1033@Y;P2057/1033@C;D2057/1033@C;RL=2057;c=1033@Y;');
        AssertDataset('language=en-GB;formatRegion=de-CH;Dec=1234.5;Dt=05.03.2024;Bo=True;Fm=1’234.5|05.03.24|Yes;Lg=2057;', TempBlob);
    end;

    [Test]
    procedure Execute_Init2057()
    var
        Rpt: Report "LT RSA Word";
    begin
        Start(2057, 0);
        Rpt.Execute('');
        Finish(Rpt.Language);
        AssertLog('I2057/1033@Y;P2057/1033@Y;D2057/1033@Y;RL=2057;c=1033@Y;');
    end;

    [Test]
    procedure SaveAsWord_Init2057_Succeeds()
    var
        Rpt: Report "LT RSA Word";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(2057, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Word, OutS);
        Finish(Rpt.Language);
        AssertLog('I2057/1033@Y;P2057/1033@Y;D2057/1033@Y;RL=2057;c=1033@Y;');
        Assert.IsTrue(TempBlob.HasValue(), 'Word output');
    end;

    [Test]
    procedure SaveAsExcel_Init2057_Succeeds()
    var
        Rpt: Report "LT RSA Excel";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(2057, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Excel, OutS);
        Finish(Rpt.Language);
        AssertLog('I2057/1033@Y;P2057/1033@Y;D2057/1033@Y;RL=2057;c=1033@Y;');
        Assert.IsTrue(TempBlob.HasValue(), 'Excel output');
    end;

    [Test]
    procedure SaveAsPdf_Init2057_Succeeds()
    var
        Rpt: Report "LT RSA Word";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(2057, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Pdf, OutS);
        Finish(Rpt.Language);
        AssertLog('I2057/1033@Y;P2057/1033@Y;D2057/1033@Y;RL=2057;c=1033@Y;');
        Assert.IsTrue(TempBlob.HasValue(), 'Pdf output');
    end;

    [Test]
    procedure SaveAsHtml_Init2057_Succeeds()
    var
        Rpt: Report "LT RSA Word";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(2057, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Html, OutS);
        Finish(Rpt.Language);
        AssertLog('I2057/1033@Y;P2057/1033@Y;D2057/1033@Y;RL=2057;c=1033@Y;');
        Assert.IsTrue(TempBlob.HasValue(), 'Html output');
    end;

    // Runs first of two tests that share KeptReport; the next one needs this one to have run.
    [Test]
    procedure GlobalVariable_ReadInOneTest()
    begin
        Start(1031, 0);
        Log.Add('b=' + Format(KeptReport.Language));
        Log.Caller();
        GlobalLanguage(1033);
        AssertLog('I1031/1033@J;b=1031;c=1033@Y;');
    end;

    // Runs after GlobalVariable_ReadInOneTest, in the same codeunit instance: KeptReport is the report that test
    // initialized, so OnInitReport does not run again and the language it set is still held.
    [Test]
    procedure GlobalVariable_ReadInOneTest_SaveAsXmlInNext()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(0, 0);
        TempBlob.CreateOutStream(OutS);
        KeptReport.SaveAs('', ReportFormat::Xml, OutS);
        Finish(KeptReport.Language);
        AssertLog('P1031/1033@J;D1031/1033@J;RL=1031;c=1033@Y;');
        AssertDataset('language=de-DE;formatRegion=en-US;Dec=1234.5;Dt=3/5/2024;Bo=True;Fm=1,234.5|03/05/24|Ja;Lg=1031;', TempBlob);
    end;

    local procedure Start(InitLanguage: Integer; PreLanguage: Integer)
    begin
        GlobalLanguage(1033);
        Log.Reset();
        Log.Setup(InitLanguage, PreLanguage);
    end;

    local procedure Finish(ReportLanguage: Integer)
    begin
        Log.Add('RL=' + Format(ReportLanguage));
        Log.Caller();
        GlobalLanguage(1033);
    end;

    local procedure AssertLog(Expected: Text)
    begin
        Expected := Expected.Replace('@Y', ':1,234.5|03/05/24|Yes');
        Expected := Expected.Replace('@J', ':1,234.5|03/05/24|Ja');
        Expected := Expected.Replace('@C', ':1’234.5|05.03.24|Yes');
        Assert.AreEqual(Expected, Log.Get(), 'Log in step order');
    end;

    // The two language attributes of the data item and every column of the saved dataset.
    local procedure AssertDataset(Expected: Text; var TempBlob: Codeunit "Temp Blob")
    var
        Doc: XmlDocument;
        DataItem: XmlNode;
        Columns: XmlNodeList;
        Column: XmlNode;
        InS: InStream;
        Actual: Text;
    begin
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        XmlDocument.ReadFrom(InS, Doc);
        Doc.SelectSingleNode('//DataItem', DataItem);
        Actual := 'language=' + AttributeOf(DataItem, 'language') + ';formatRegion=' + AttributeOf(DataItem, 'formatRegion') + ';';
        DataItem.SelectNodes('Columns/Column', Columns);
        foreach Column in Columns do
            Actual += AttributeOf(Column, 'name') + '=' + Column.AsXmlElement().InnerText() + ';';
        Assert.AreEqual(Expected, Actual, 'Dataset');
    end;

    local procedure AttributeOf(Node: XmlNode; Name: Text): Text
    var
        Attribute: XmlAttribute;
    begin
        Node.AsXmlElement().Attributes().Get(Name, Attribute);
        exit(Attribute.Value());
    end;
}
