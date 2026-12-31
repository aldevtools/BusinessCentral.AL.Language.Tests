// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-language-method
// Scope: in-scope
// Fixtures used: from app "AL Language XApp Xliff Both" (XsReportLanguage.al): log codeunit 65191, table 65192, reports
// 65190 (plain), 65191 (FormatRegion de-CH), 65193 (labels block), 65194 (custom layout); that app has de-DE and de-AT
// translation files and no en-GB file.
// Facts: the language of a saved dataset is the one OnInitReport assigned to CurrReport.Language; without it the one
// OnPreReport assigns; without both the session language. The whole dataset follows it: the language attributes, the
// report request, the DateAndTime text, the IncludeCaption captions and the report labels. A FormatRegion (property or
// report variable) changes formatRegion only. The custom document merger gets the same dataset.
// Dataset text: the two root attributes; Language/FormatRegion of the report request; every label as name=text; the two
// data item attributes; the columns as name=text, a decimal column with its decimalformatter.
// Dates and decimals inside columns are in TestReportLanguageSaveAs.al.
// Not measured: a session language other than 1033 together with an assigned language; Print; Excel, Html and Word
// built-in output; static Report.SaveAs with labels; the report caption in the dataset.

codeunit 53845 "Test Report Language Texts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT XS Lang Log";

    [Test]
    procedure SaveAsXml_NothingAssigned_SourceTexts()
    var
        Rpt: Report "LT XS Lang Labels";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 0, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=en-US;formatRegion=en-US;request=en-US/en-US;AmtCaption=AmtCap;LblA=Alpha;item=en-US/en-US;' +
            'Amt=5 #,##0.00;Lg=1033;', 'en-US', Xml(TempBlob));
    end;

    [Test]
    procedure SaveAsXml_Init1031_CaptionAndLabelInDeDE()
    var
        Rpt: Report "LT XS Lang Labels";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 1031, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=de-DE;formatRegion=en-US;request=de-DE/en-US;AmtCaption=AmtCap-DE;LblA=Alpha-DE;item=de-DE/en-US;' +
            'Amt=5 #,##0.00;Lg=1031;', 'de-DE', Xml(TempBlob));
    end;

    // en-GB: the app has no translation file for it, so the caption and label stay the source texts.
    [Test]
    procedure SaveAsXml_Init2057_NoTranslation_SourceTexts()
    var
        Rpt: Report "LT XS Lang Labels";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 2057, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=en-GB;formatRegion=en-US;request=en-GB/en-US;AmtCaption=AmtCap;LblA=Alpha;item=en-GB/en-US;' +
            'Amt=5 #,##0.00;Lg=2057;', 'en-GB', Xml(TempBlob));
    end;

    [Test]
    procedure SaveAsXml_Init3079_CaptionAndLabelInDeAT()
    var
        Rpt: Report "LT XS Lang Labels";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 3079, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=de-AT;formatRegion=en-US;request=de-AT/en-US;AmtCaption=AmtCap-AT;LblA=Alpha-AT;item=de-AT/en-US;' +
            'Amt=5 #,##0.00;Lg=3079;', 'de-AT', Xml(TempBlob));
    end;

    [Test]
    procedure SaveAsXml_Init3079_PreReport1031_TextsStayDeAT()
    var
        Rpt: Report "LT XS Lang Labels";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 3079, 1031);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=de-AT;formatRegion=en-US;request=de-AT/en-US;AmtCaption=AmtCap-AT;LblA=Alpha-AT;item=de-AT/en-US;' +
            'Amt=5 #,##0.00;Lg=3079;', 'de-AT', Xml(TempBlob));
    end;

    [Test]
    procedure SaveAsXml_PreReport1031Only_TextsInDeDE()
    var
        Rpt: Report "LT XS Lang Labels";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 0, 1031);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=de-DE;formatRegion=en-US;request=de-DE/en-US;AmtCaption=AmtCap-DE;LblA=Alpha-DE;item=de-DE/en-US;' +
            'Amt=5 #,##0.00;Lg=1031;', 'de-DE', Xml(TempBlob));
    end;

    [Test]
    procedure SaveAsXml_NoLabelsBlock_Init1031_PreReport2057_CaptionInDeDE()
    var
        Rpt: Report "LT XS Lang Plain";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 1031, 2057);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=de-DE;formatRegion=en-US;request=de-DE/en-US;AmtCaption=AmtCap-DE;item=de-DE/en-US;' +
            'Amt=5 #,##0.00;Lg=1031;', 'de-DE', Xml(TempBlob));
    end;

    [Test]
    procedure SaveAsXml_FormatRegionProperty_Init1031_CaptionInDeDE()
    var
        Rpt: Report "LT XS Lang Region";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 1031, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=de-DE;formatRegion=de-CH;request=de-DE/de-CH;AmtCaption=AmtCap-DE;item=de-DE/de-CH;' +
            'Amt=5 #,##0.00;Lg=1031;', 'de-DE', Xml(TempBlob));
    end;

    [Test]
    procedure SaveAsXml_VariableFormatRegion_Init1031_TextsInDeDE()
    var
        Rpt: Report "LT XS Lang Labels";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 1031, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.FormatRegion := 'de-CH';
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=de-DE;formatRegion=de-CH;request=de-DE/de-CH;AmtCaption=AmtCap-DE;LblA=Alpha-DE;item=de-DE/de-CH;' +
            'Amt=5 #,##0.00;Lg=1031;', 'de-DE', Xml(TempBlob));
    end;

    [Test]
    procedure SaveAsXml_Session1031_TextsInDeDE()
    var
        Rpt: Report "LT XS Lang Labels";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1031, 0, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        GlobalLanguage(1033);
        AssertDataset(
            'language=de-DE;formatRegion=en-US;request=de-DE/en-US;AmtCaption=AmtCap-DE;LblA=Alpha-DE;item=de-DE/en-US;' +
            'Amt=5 #,##0.00;Lg=1031;', 'de-DE', Xml(TempBlob));
    end;

    [Test]
    procedure SaveAsXml_Session3079_TextsInDeAT()
    var
        Rpt: Report "LT XS Lang Labels";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(3079, 0, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        GlobalLanguage(1033);
        AssertDataset(
            'language=de-AT;formatRegion=en-US;request=de-AT/en-US;AmtCaption=AmtCap-AT;LblA=Alpha-AT;item=de-AT/en-US;' +
            'Amt=5 #,##0.00;Lg=3079;', 'de-AT', Xml(TempBlob));
    end;

    [Test]
    procedure SaveAsPdf_CustomLayout_Init1031_MergerGetsDeDETexts()
    var
        Rpt: Report "LT XS Lang Custom";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 1031, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Pdf, OutS);
        AssertDataset(
            'language=de-DE;formatRegion=en-US;request=de-DE/en-US;AmtCaption=AmtCap-DE;LblA=Alpha-DE;item=de-DE/en-US;' +
            'Amt=5 #,##0.00;Lg=1031;', 'de-DE', Log.GetMergerXml());
    end;

    [Test]
    procedure SaveAsWord_CustomLayout_Init1031_MergerGetsDeDETexts()
    var
        Rpt: Report "LT XS Lang Custom";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 1031, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Word, OutS);
        AssertDataset(
            'language=de-DE;formatRegion=en-US;request=de-DE/en-US;AmtCaption=AmtCap-DE;LblA=Alpha-DE;item=de-DE/en-US;' +
            'Amt=5 #,##0.00;Lg=1031;', 'de-DE', Log.GetMergerXml());
    end;

    [Test]
    procedure SaveAsPdf_CustomLayout_PreReport1031Only_MergerGetsDeDETexts()
    var
        Rpt: Report "LT XS Lang Custom";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 0, 1031);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Pdf, OutS);
        AssertDataset(
            'language=de-DE;formatRegion=en-US;request=de-DE/en-US;AmtCaption=AmtCap-DE;LblA=Alpha-DE;item=de-DE/en-US;' +
            'Amt=5 #,##0.00;Lg=1031;', 'de-DE', Log.GetMergerXml());
    end;

    local procedure Start(SessionLanguage: Integer; InitLanguage: Integer; PreLanguage: Integer)
    var
        Row: Record "LT XS Lang Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Amt := 5;
        Row.Insert();
        Log.Setup(InitLanguage, PreLanguage);
        GlobalLanguage(SessionLanguage);
    end;

    local procedure Xml(var TempBlob: Codeunit "Temp Blob") Result: Text
    var
        InS: InStream;
        Line: Text;
    begin
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line;
        end;
    end;

    local procedure AssertDataset(Expected: Text; Culture: Text; Content: Text)
    var
        Doc: XmlDocument;
        Root: XmlNode;
        Request: XmlNode;
        DataItem: XmlNode;
        Nodes: XmlNodeList;
        Node: XmlNode;
        Formatter: XmlAttribute;
        Actual: Text;
    begin
        Assert.AreNotEqual('', Content, 'no dataset');
        if StrPos(Content, '?>') > 0 then
            Content := CopyStr(Content, StrPos(Content, '?>') + 2);
        XmlDocument.ReadFrom(Content, Doc);
        Doc.SelectSingleNode('/ReportDataSet', Root);
        Root.SelectSingleNode('BCReportInformation/ReportRequest', Request);
        Actual := 'language=' + AttributeOf(Root, 'language') + ';formatRegion=' + AttributeOf(Root, 'formatRegion') + ';';
        Actual += 'request=' + TextOf(Request, 'Language') + '/' + TextOf(Request, 'FormatRegion') + ';';
        Root.SelectNodes('Labels/Label', Nodes);
        foreach Node in Nodes do
            Actual += AttributeOf(Node, 'name') + '=' + Node.AsXmlElement().InnerText() + ';';
        Root.SelectSingleNode('DataItems/DataItem', DataItem);
        Actual += 'item=' + AttributeOf(DataItem, 'language') + '/' + AttributeOf(DataItem, 'formatRegion') + ';';
        DataItem.SelectNodes('Columns/Column', Nodes);
        foreach Node in Nodes do begin
            Actual += AttributeOf(Node, 'name') + '=' + Node.AsXmlElement().InnerText();
            if Node.AsXmlElement().Attributes().Get('decimalformatter', Formatter) then
                Actual += ' ' + Formatter.Value();
            Actual += ';';
        end;
        Assert.AreEqual(Expected, Actual, 'Dataset');
        AssertDateAndTime(Culture, Request);
    end;

    // The text of the run's date and time, checked by the parts that do not depend on the day of the run:
    // en-US "Thursday, December 31, 2026 8:23:11 AM", en-GB "31 December 2026 08:23:11",
    // de-DE and de-AT "Donnerstag, 31. Dezember 2026 08:23:11".
    local procedure AssertDateAndTime(Culture: Text; Request: XmlNode)
    var
        DateAndTime: Text;
        Year: Text;
    begin
        DateAndTime := TextOf(Request, 'DateAndTime');
        Year := TextOf(Request, 'DateTimeValues/Year');
        case Culture of
            'en-US':
                begin
                    Assert.IsTrue(DateAndTime.Contains(', ' + Year + ' '), DateAndTime);
                    Assert.IsTrue(DateAndTime.EndsWith('M'), DateAndTime);
                end;
            'en-GB':
                begin
                    Assert.IsTrue(DateAndTime.Contains(' ' + Year + ' '), DateAndTime);
                    Assert.IsFalse(DateAndTime.Contains(','), DateAndTime);
                    Assert.IsFalse(DateAndTime.EndsWith('M'), DateAndTime);
                end;
            else begin
                Assert.IsTrue(DateAndTime.Contains(TextOf(Request, 'DateTimeValues/DayNumber') + '. '), DateAndTime);
                Assert.IsTrue(DateAndTime.Contains(' ' + Year + ' '), DateAndTime);
                Assert.IsFalse(DateAndTime.EndsWith('M'), DateAndTime);
            end;
        end;
    end;

    local procedure TextOf(Node: XmlNode; Path: Text): Text
    var
        Child: XmlNode;
    begin
        Node.SelectSingleNode(Path, Child);
        exit(Child.AsXmlElement().InnerText());
    end;

    local procedure AttributeOf(Node: XmlNode; Name: Text): Text
    var
        Attribute: XmlAttribute;
    begin
        Node.AsXmlElement().Attributes().Get(Name, Attribute);
        exit(Attribute.Value());
    end;
}
