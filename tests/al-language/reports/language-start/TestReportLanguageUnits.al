// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-language-method
// Scope: in-scope
// Fixtures used: from app "AL Language XApp Xliff Both" (XsReportUnits.al): log codeunit 65224, table 65197, reports
// 65197 (units), 65198 (sources, custom layout), 65224 (FormatRegion de-DE), 65225 and its extension 65225. The
// CaptionClass resolver for area 65195 is "LT XS Text Subscriber"; it shows the Language it got.
// Facts, for the Xml dataset of SaveAs: the report language is the report variable's Language, else the one
// OnInitReport or OnPreReport assigns, else the session's. A text without a unit in that language takes the en-US
// unit before the source text, also when the language is en-US; de-AT takes the de-DE unit before the en-US one. A
// FormatRegion does not change the texts. A static Report.SaveAs writes the texts a SaveAs on a variable writes.
// ObjectId(true) called on a report variable outside the run follows the session language. From BC 29 the header's
// ReportCaption is in the report language; BC 28 writes no ReportCaption.
// Dataset text: the two root attributes, every label as name=text, the columns as name=text.
// Not measured: company captions and Base Application field captions with a German language app installed; Print,
// Word, Excel and Html built-in output; a caption unit of another app; a nested SaveAs with en-US units; fallback for
// other cultures; the header on BC 27; the header's CompanyName before BC 29 and for a company with a country.
// From BC 29 the header's CompanyName is the Name of the Company Information record, empty without a record, in
// every report language.

codeunit 53846 "Test Report Language Units"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT XS Unit Log";

    [Test]
    procedure PreReport1031Only_TextsInDeDE()
    var
        Rpt: Report "LT XS Source Report";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 0, 1031);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=de-DE;formatRegion=en-US;PlainCaption=PlainCap-DE;CcCaption=CC-arg1031;LblA=Alpha-DE;' +
            'Plain=0;Cc=0;Amt=1234.5;Oid=Report RepCap-DE;Fc=PlainCap-DE;Lg=1031;GLg=1033;', Xml(TempBlob));
    end;

    [Test]
    procedure Session1031_TextsInDeDE()
    var
        Rpt: Report "LT XS Source Report";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1031, 0, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=de-DE;formatRegion=en-US;PlainCaption=PlainCap-DE;CcCaption=CC-arg1031;LblA=Alpha-DE;' +
            'Plain=0;Cc=0;Amt=1234.5;Oid=Report RepCap-DE;Fc=PlainCap-DE;Lg=1031;GLg=1031;', Xml(TempBlob));
    end;

    [Test]
    procedure Session2057_TextsInEnGB()
    var
        Rpt: Report "LT XS Source Report";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(2057, 0, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=en-GB;formatRegion=en-US;PlainCaption=PlainCap-GB;CcCaption=CC-arg2057;LblA=Alpha-GB;' +
            'Plain=0;Cc=0;Amt=1234.5;Oid=Report RepCap-GB;Fc=PlainCap-GB;Lg=2057;GLg=2057;', Xml(TempBlob));
    end;

    [Test]
    procedure ExtensionColumnOnly_Variable1031_CaptionClassGets1031()
    var
        Rpt: Report "LT XS Ext Caption";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 0, 0);
        Rpt.Language := 1031;
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=de-DE;formatRegion=en-US;CcCaption=CC-arg1031;Id=1;Lg=1031;Cc=0;', Xml(TempBlob));
    end;

    [Test]
    procedure Units_Session1033_EnUSUnitBeforeSource()
    var
        Rpt: Report "LT XS Unit Report";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 0, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=en-US;formatRegion=en-US;' +
            'N0Caption=N0Cap;U1Caption=U1Cap-US;BCaption=BCap-US;GCaption=GCap;D1Caption=D1Cap;DUCaption=DUCap-US;' +
            'LblN0=N0Lbl;LblU1=U1Lbl-US;LblB=BLbl-US;LblG=GLbl;LblD1=D1Lbl;LblDU=DULbl-US;' +
            'N0=0;U1=0;B=0;G=0;D1=0;DU=0;Oid=Report TxtCap-US;Lg=1033;', Xml(TempBlob));
    end;

    [Test]
    procedure Units_Session1031_DeDEUnitElseEnUSUnit()
    var
        Rpt: Report "LT XS Unit Report";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1031, 0, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=de-DE;formatRegion=en-US;' +
            'N0Caption=N0Cap;U1Caption=U1Cap-US;BCaption=BCap-US;GCaption=GCap;D1Caption=D1Cap-DE;DUCaption=DUCap-DE;' +
            'LblN0=N0Lbl;LblU1=U1Lbl-US;LblB=BLbl-US;LblG=GLbl;LblD1=D1Lbl-DE;LblDU=DULbl-DE;' +
            'N0=0;U1=0;B=0;G=0;D1=0;DU=0;Oid=Report TxtCap-US;Lg=1031;', Xml(TempBlob));
    end;

    [Test]
    procedure Units_Variable2057_EnGBUnitElseEnUSUnit()
    var
        Rpt: Report "LT XS Unit Report";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 0, 0);
        Rpt.Language := 2057;
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=en-GB;formatRegion=en-US;' +
            'N0Caption=N0Cap;U1Caption=U1Cap-US;BCaption=BCap-GB;GCaption=GCap-GB;D1Caption=D1Cap;DUCaption=DUCap-US;' +
            'LblN0=N0Lbl;LblU1=U1Lbl-US;LblB=BLbl-GB;LblG=GLbl-GB;LblD1=D1Lbl;LblDU=DULbl-US;' +
            'N0=0;U1=0;B=0;G=0;D1=0;DU=0;Oid=Report TxtCap-US;Lg=2057;', Xml(TempBlob));
    end;

    [Test]
    procedure Units_Session3079_DeDEUnitBeforeEnUSUnit()
    var
        Rpt: Report "LT XS Unit Report";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(3079, 0, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=de-AT;formatRegion=en-US;' +
            'N0Caption=N0Cap;U1Caption=U1Cap-US;BCaption=BCap-US;GCaption=GCap;D1Caption=D1Cap-DE;DUCaption=DUCap-DE;' +
            'LblN0=N0Lbl;LblU1=U1Lbl-US;LblB=BLbl-US;LblG=GLbl;LblD1=D1Lbl-DE;LblDU=DULbl-DE;' +
            'N0=0;U1=0;B=0;G=0;D1=0;DU=0;Oid=Report TxtCap-US;Lg=3079;', Xml(TempBlob));
    end;

    [Test]
    procedure FormatRegionProperty_PreReport1031_TextsInDeDE()
    var
        Rpt: Report "LT XS Source Region";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 0, 1031);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=de-DE;formatRegion=de-DE;PlainCaption=PlainCap-DE;CcCaption=CC-arg1031;LblA=Alpha-DE;' +
            'Plain=0;Cc=0;Amt=1234,5;Oid=Report RepCap-DE;Fc=PlainCap-DE;Lg=1031;GLg=1033;', Xml(TempBlob));
    end;

    [Test]
    procedure StaticSaveAs_Session1031_TextsInDeDE()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1031, 0, 0);
        TempBlob.CreateOutStream(OutS);
        Report.SaveAs(Report::"LT XS Source Report", '', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=de-DE;formatRegion=en-US;PlainCaption=PlainCap-DE;CcCaption=CC-arg1031;LblA=Alpha-DE;' +
            'Plain=0;Cc=0;Amt=1234.5;Oid=Report RepCap-DE;Fc=PlainCap-DE;Lg=1031;GLg=1031;', Xml(TempBlob));
    end;

    [Test]
    procedure StaticSaveAs_Init1031_TextsInDeDE()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 1031, 0);
        TempBlob.CreateOutStream(OutS);
        Report.SaveAs(Report::"LT XS Source Report", '', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=de-DE;formatRegion=en-US;PlainCaption=PlainCap-DE;CcCaption=CC-arg1031;LblA=Alpha-DE;' +
            'Plain=0;Cc=0;Amt=1234.5;Oid=Report RepCap-DE;Fc=PlainCap-DE;Lg=1031;GLg=1033;', Xml(TempBlob));
    end;

    [Test]
    procedure Variable1031_ObjectIdOutsideTheRunStaysSessionLanguage()
    var
        Rpt: Report "LT XS Source Report";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 0, 0);
        Rpt.Language := 1031;
        Assert.AreEqual('Report RepCap', Rpt.ObjectId(true), 'ObjectId before SaveAs');
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertDataset(
            'language=de-DE;formatRegion=en-US;PlainCaption=PlainCap-DE;CcCaption=CC-arg1031;LblA=Alpha-DE;' +
            'Plain=0;Cc=0;Amt=1234.5;Oid=Report RepCap-DE;Fc=PlainCap-DE;Lg=1031;GLg=1033;', Xml(TempBlob));
        Assert.AreEqual('Report RepCap', Rpt.ObjectId(true), 'ObjectId after SaveAs');
    end;

    [Test]
    procedure Header_Init2057_ReportCaption()
    var
        Rpt: Report "LT XS Source Report";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 2057, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertHeaderReportCaption(Xml(TempBlob));
    end;

    [Test]
    procedure Header_Session2057_ReportCaption()
    var
        Rpt: Report "LT XS Source Report";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(2057, 0, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        AssertHeaderReportCaption(Xml(TempBlob));
    end;

#if BC29PLUS
    [Test]
    procedure Header_CompanyInformationName_IsTheCompanyNameInEveryLanguage()
    var
        CompanyInformation: Record "Company Information";
    begin
        CompanyInformation.DeleteAll();
        CompanyInformation.Init();
        CompanyInformation.Name := 'Probe Company';
        CompanyInformation.Address := 'Probe Street 1';
        CompanyInformation.City := 'Probe City';
        CompanyInformation."VAT Registration No." := 'VAT123';
        CompanyInformation.Insert();
        AssertCompanyNameInEveryLanguage('Probe Company');
    end;

    [Test]
    procedure Header_NoCompanyInformation_CompanyNameIsEmptyInEveryLanguage()
    var
        CompanyInformation: Record "Company Information";
    begin
        CompanyInformation.DeleteAll();
        AssertCompanyNameInEveryLanguage('');
    end;

    // Session language, language OnInitReport assigns, language of the report variable (0 = none).
    local procedure AssertCompanyNameInEveryLanguage(Expected: Text)
    begin
        Assert.AreEqual(Expected, HeaderCompanyName(1033, 0, 0), 'session 1033');
        Assert.AreEqual(Expected, HeaderCompanyName(1031, 0, 0), 'session 1031');
        Assert.AreEqual(Expected, HeaderCompanyName(2057, 0, 0), 'session 2057');
        Assert.AreEqual(Expected, HeaderCompanyName(3079, 0, 0), 'session 3079');
        Assert.AreEqual(Expected, HeaderCompanyName(1033, 1031, 0), 'OnInitReport 1031');
        Assert.AreEqual(Expected, HeaderCompanyName(1033, 0, 1031), 'variable 1031');
    end;

    local procedure HeaderCompanyName(SessionLanguage: Integer; InitLanguage: Integer; VariableLanguage: Integer): Text
    var
        Rpt: Report "LT XS Source Report";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Doc: XmlDocument;
        Node: XmlNode;
    begin
        Start(SessionLanguage, InitLanguage, 0);
        if VariableLanguage <> 0 then
            Rpt.Language := VariableLanguage;
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        ReadDataset(Xml(TempBlob), Doc);
        Assert.IsTrue(Doc.SelectSingleNode('//CompanyMetadata/CompanyName', Node), 'no CompanyName');
        exit(Node.AsXmlElement().InnerText());
    end;
#endif

    [Test]
    procedure CustomLayout_Init1031_MergerGetsEveryTextSourceInDeDE()
    var
        Rpt: Report "LT XS Source Report";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Start(1033, 1031, 0);
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Pdf, OutS);
        AssertDataset(
            'language=de-DE;formatRegion=en-US;PlainCaption=PlainCap-DE;CcCaption=CC-arg1031;LblA=Alpha-DE;' +
            'Plain=0;Cc=0;Amt=1234.5;Oid=Report RepCap-DE;Fc=PlainCap-DE;Lg=1031;GLg=1033;', Log.GetMergerXml());
    end;

    local procedure Start(SessionLanguage: Integer; InitLanguage: Integer; PreLanguage: Integer)
    var
        Row: Record "LT XS Unit Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Amt := 1234.5;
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

    local procedure ReadDataset(Content: Text; var Doc: XmlDocument)
    begin
        Assert.AreNotEqual('', Content, 'no dataset');
        if StrPos(Content, '?>') > 0 then
            Content := CopyStr(Content, StrPos(Content, '?>') + 2);
        XmlDocument.ReadFrom(Content, Doc);
    end;

    local procedure AssertDataset(Expected: Text; Content: Text)
    var
        Doc: XmlDocument;
        Root: XmlNode;
        DataItem: XmlNode;
        Nodes: XmlNodeList;
        Node: XmlNode;
        Actual: Text;
    begin
        ReadDataset(Content, Doc);
        Doc.SelectSingleNode('/ReportDataSet', Root);
        Actual := 'language=' + AttributeOf(Root, 'language') + ';formatRegion=' + AttributeOf(Root, 'formatRegion') + ';';
        Root.SelectNodes('Labels/Label', Nodes);
        foreach Node in Nodes do
            Actual += AttributeOf(Node, 'name') + '=' + WithoutResolverLanguage(Node.AsXmlElement().InnerText()) + ';';
        Root.SelectSingleNode('DataItems/DataItem', DataItem);
        DataItem.SelectNodes('Columns/Column', Nodes);
        foreach Node in Nodes do
            Actual += AttributeOf(Node, 'name') + '=' + Node.AsXmlElement().InnerText() + ';';
        Assert.AreEqual(Expected, Actual, 'Dataset');
    end;

    // The resolver appends "-gl<GlobalLanguage()>" to its caption. That part can come from an earlier run of the same
    // session, so only the Language argument is compared.
    local procedure WithoutResolverLanguage(Value: Text): Text
    begin
        if StrPos(Value, '-gl') = 0 then
            exit(Value);
        exit(CopyStr(Value, 1, StrPos(Value, '-gl') - 1));
    end;

    // Both header cases run in en-GB, where the report caption has a unit.
    local procedure AssertHeaderReportCaption(Content: Text)
    var
        Doc: XmlDocument;
        Root: XmlNode;
        Node: XmlNode;
    begin
        ReadDataset(Content, Doc);
        Doc.SelectSingleNode('/ReportDataSet', Root);
        Assert.AreEqual('en-GB', AttributeOf(Root, 'language'), 'language');
#if BC29PLUS
        Assert.IsTrue(Doc.SelectSingleNode('//ReportCaption', Node), 'no ReportCaption');
        Assert.AreEqual('RepCap-GB', Node.AsXmlElement().InnerText(), 'ReportCaption');
#else
#if BC28PLUS
        Assert.IsFalse(Doc.SelectSingleNode('//ReportCaption', Node), 'ReportCaption');
#endif
#endif
    end;

    local procedure AttributeOf(Node: XmlNode; Name: Text): Text
    var
        Attribute: XmlAttribute;
    begin
        Node.AsXmlElement().Attributes().Get(Name, Attribute);
        exit(Attribute.Value());
    end;
}
