// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-language-method
// Scope: in-scope
// Fixtures used: from app "AL Language XApp Xliff Both" (XsReportLanguage.al): log codeunit 65191, table 65192, reports
// 65190 (plain), 65191 (FormatRegion de-CH), 65193 (labels block), 65194 (custom layout); that app has de-DE and de-AT
// translation files and no en-GB unit for these objects.
// Facts: the language of a saved dataset is the one OnInitReport assigned to CurrReport.Language; without it the one
// OnPreReport assigns; without both the session language. The whole dataset follows it: the language attributes, the
// report request, the DateAndTime text, the IncludeCaption captions and the report labels. A FormatRegion (property or
// report variable) changes formatRegion only. The custom document merger gets the same dataset.
// Dataset text: the two root attributes; Language/FormatRegion of the report request; every label as name=text; the two
// data item attributes; the columns as name=text, a decimal column with its decimalformatter.
// Dates and decimals inside columns are in TestReportLanguageSaveAs.al.
// Text sources (XsReportLanguageTexts.al: table 65195 and its extension, reports 65195 and 65196, report extension
// 65195, subscriber codeunit 65195): the report variable's Language wins over OnInitReport's and OnPreReport's; a
// report saved while another runs takes its own language, else the running one, and leaves the outer's as it was.
// Every text is read in that language: table, table extension and report extension captions, labels, ObjectId(true),
// FieldCaption. A field without Caption and a modified caption translate too. de-AT without a unit takes the de-DE
// unit, de-DE never a de-AT one; without unit or file the text is the source. CaptionML DEU serves de-DE and de-AT,
// ENU everything else, and beats the unit of a label. CaptionClass gets the report language. BC calls its resolver once
// per expression and language and keeps the caption: GlobalLanguage() inside the resolver is the session language at
// that first call, not the report language, and a later call with another session language still returns the first
// caption. Each test therefore uses its own expression. These datasets are compared without the data columns, except
// ObjectId, Language, FieldCaption and GlobalLanguage.
// Not measured: a session language other than 1033 together with an assigned language; Print; Excel, Html and Word
// built-in output; static Report.SaveAs with labels; a caption unit of another app; other sibling cultures than de-AT.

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

    [Test]
    procedure TextSources_NothingAssigned_SourceTexts()
    begin
        StartTexts(1033, 0, 0);
        AssertTexts(
            'language=en-US;formatRegion=en-US;PlainCaption=PlainCap;NoCapCaption=NoCap;MlCaption=MlEn;MlNoCaption=MlNoEn;' +
            'ModiCaption=ModNew;CcCaption=CC-arg1033-gl1033;OnlyDECaption=OnlyDECap;OnlyATCaption=OnlyATCap;' +
            'NoUnitCaption=NoUnitCap;InExtCaption=InExtCap;LblMl=LmlEn;LblA=Alpha;LblSib=Sib;LblNone=NoneLbl;RxCaption=RxCap;' +
            'LblExt=ExtLbl;Oid=Report RepCap;Lg=1033;Fc=PlainCap;', SaveTexts(0));
    end;

    [Test]
    procedure TextSources_Init1031_EveryTextInDeDE()
    begin
        StartTexts(1033, 1031, 0);
        AssertTexts(
            'language=de-DE;formatRegion=en-US;PlainCaption=PlainCap-DE;NoCapCaption=NoCap-DE;MlCaption=MlDe;MlNoCaption=MlNoEn;' +
            'ModiCaption=ModNew-DE;CcCaption=CC-arg1031-gl1033;OnlyDECaption=OnlyDECap-DE;OnlyATCaption=OnlyATCap;' +
            'NoUnitCaption=NoUnitCap;InExtCaption=InExtCap-DE;LblMl=LmlDe;LblA=Alpha-DE;LblSib=Sib-DE;LblNone=NoneLbl;' +
            'RxCaption=RxCap-DE;LblExt=ExtLbl-DE;Oid=Report RepCap-DE;Lg=1031;Fc=PlainCap-DE;', SaveTexts(0));
    end;

    [Test]
    procedure TextSources_Init3079_DeATUnitElseDeDEUnit()
    begin
        StartTexts(1033, 3079, 0);
        AssertTexts(
            'language=de-AT;formatRegion=en-US;PlainCaption=PlainCap-AT;NoCapCaption=NoCap-AT;MlCaption=MlDe;MlNoCaption=MlNoEn;' +
            'ModiCaption=ModNew-AT;CcCaption=CC-arg3079-gl1033;OnlyDECaption=OnlyDECap-DE;OnlyATCaption=OnlyATCap-AT;' +
            'NoUnitCaption=NoUnitCap;InExtCaption=InExtCap-AT;LblMl=LmlDe;LblA=Alpha-AT;LblSib=Sib-DE;LblNone=NoneLbl;' +
            'RxCaption=RxCap-AT;LblExt=ExtLbl-AT;Oid=Report RepCap-AT;Lg=3079;Fc=PlainCap-AT;', SaveTexts(0));
    end;

    [Test]
    procedure TextSources_Init2057_NoTranslationFile_SourceAndENUTexts()
    begin
        StartTexts(1033, 2057, 0);
        AssertTexts(
            'language=en-GB;formatRegion=en-US;PlainCaption=PlainCap;NoCapCaption=NoCap;MlCaption=MlEn;MlNoCaption=MlNoEn;' +
            'ModiCaption=ModNew;CcCaption=CC-arg2057-gl1033;OnlyDECaption=OnlyDECap;OnlyATCaption=OnlyATCap;' +
            'NoUnitCaption=NoUnitCap;InExtCaption=InExtCap;LblMl=LmlEn;LblA=Alpha;LblSib=Sib;LblNone=NoneLbl;RxCaption=RxCap;' +
            'LblExt=ExtLbl;Oid=Report RepCap;Lg=2057;Fc=PlainCap;', SaveTexts(0));
    end;

    [Test]
    procedure TextSources_Variable1031_TextsInDeDE()
    begin
        StartTexts(1033, 0, 0);
        AssertTexts(
            'language=de-DE;formatRegion=en-US;PlainCaption=PlainCap-DE;NoCapCaption=NoCap-DE;MlCaption=MlDe;MlNoCaption=MlNoEn;' +
            'ModiCaption=ModNew-DE;CcCaption=CC-arg1031-gl1033;OnlyDECaption=OnlyDECap-DE;OnlyATCaption=OnlyATCap;' +
            'NoUnitCaption=NoUnitCap;InExtCaption=InExtCap-DE;LblMl=LmlDe;LblA=Alpha-DE;LblSib=Sib-DE;LblNone=NoneLbl;' +
            'RxCaption=RxCap-DE;LblExt=ExtLbl-DE;Oid=Report RepCap-DE;Lg=1031;Fc=PlainCap-DE;', SaveTexts(1031));
    end;

    [Test]
    procedure TextSources_Init3079_Variable1031_VariableWins()
    begin
        StartTexts(1033, 3079, 0);
        AssertTexts(
            'language=de-DE;formatRegion=en-US;PlainCaption=PlainCap-DE;NoCapCaption=NoCap-DE;MlCaption=MlDe;MlNoCaption=MlNoEn;' +
            'ModiCaption=ModNew-DE;CcCaption=CC-arg1031-gl1033;OnlyDECaption=OnlyDECap-DE;OnlyATCaption=OnlyATCap;' +
            'NoUnitCaption=NoUnitCap;InExtCaption=InExtCap-DE;LblMl=LmlDe;LblA=Alpha-DE;LblSib=Sib-DE;LblNone=NoneLbl;' +
            'RxCaption=RxCap-DE;LblExt=ExtLbl-DE;Oid=Report RepCap-DE;Lg=1031;Fc=PlainCap-DE;', SaveTexts(1031));
    end;

    [Test]
    procedure TextSources_PreReport1031_Variable3079_VariableWins()
    begin
        StartTexts(1033, 0, 1031);
        AssertTexts(
            'language=de-AT;formatRegion=en-US;PlainCaption=PlainCap-AT;NoCapCaption=NoCap-AT;MlCaption=MlDe;MlNoCaption=MlNoEn;' +
            'ModiCaption=ModNew-AT;CcCaption=CC-arg3079-gl1033;OnlyDECaption=OnlyDECap-DE;OnlyATCaption=OnlyATCap-AT;' +
            'NoUnitCaption=NoUnitCap;InExtCaption=InExtCap-AT;LblMl=LmlDe;LblA=Alpha-AT;LblSib=Sib-DE;LblNone=NoneLbl;' +
            'RxCaption=RxCap-AT;LblExt=ExtLbl-AT;Oid=Report RepCap-AT;Lg=3079;Fc=PlainCap-AT;', SaveTexts(3079));
    end;

    [Test]
    procedure TextSources_Session3079_CaptionClassGlobalLanguageIsSessionLanguage()
    var
        Content: Text;
    begin
        StartTexts(3079, 0, 0);
        Content := SaveTexts(0);
        GlobalLanguage(1033);
        AssertTexts(
            'language=de-AT;formatRegion=en-US;PlainCaption=PlainCap-AT;NoCapCaption=NoCap-AT;MlCaption=MlDe;MlNoCaption=MlNoEn;' +
            'ModiCaption=ModNew-AT;CcCaption=CC-arg3079-gl3079;OnlyDECaption=OnlyDECap-DE;OnlyATCaption=OnlyATCap-AT;' +
            'NoUnitCaption=NoUnitCap;InExtCaption=InExtCap-AT;LblMl=LmlDe;LblA=Alpha-AT;LblSib=Sib-DE;LblNone=NoneLbl;' +
            'RxCaption=RxCap-AT;LblExt=ExtLbl-AT;Oid=Report RepCap-AT;Lg=3079;Fc=PlainCap-AT;', Content);
    end;

    // The second run has another session language and the same expression and report language: the resolver's first
    // caption, with the first session language, is used again.
    [Test]
    procedure TextSources_SameExpressionAndLanguage_FirstCaptionIsKept()
    var
        First: Text;
        Second: Text;
        Expected: Text;
    begin
        StartTexts(1033, 0, 0);
        First := SaveTexts(2057);
        GlobalLanguage(2057);
        Second := SaveTexts(2057);
        GlobalLanguage(1033);
        Expected :=
            'language=en-GB;formatRegion=en-US;PlainCaption=PlainCap;NoCapCaption=NoCap;MlCaption=MlEn;MlNoCaption=MlNoEn;' +
            'ModiCaption=ModNew;CcCaption=CC-arg2057-gl1033;OnlyDECaption=OnlyDECap;OnlyATCaption=OnlyATCap;' +
            'NoUnitCaption=NoUnitCap;InExtCaption=InExtCap;LblMl=LmlEn;LblA=Alpha;LblSib=Sib;LblNone=NoneLbl;RxCaption=RxCap;' +
            'LblExt=ExtLbl;Oid=Report RepCap;Lg=2057;Fc=PlainCap;';
        AssertTexts(Expected, First);
        AssertTexts(Expected, Second);
    end;

    [Test]
    procedure NestedSaveAs_Outer2057_Inner1031_EachKeepsItsLanguage()
    begin
        StartTexts(1033, 1031, 0);
        Log.SetOuterLanguage(2057);
        AssertTexts(
            'language=en-GB;formatRegion=en-US;PlainCaption=PlainCap;LblA=Alpha;Lg=2057;GLg=1033;', SaveOuter());
        Assert.AreEqual('Lg=2057;GLg=1033;', Log.GetAfterInner(), 'outer after the inner SaveAs');
        AssertTexts(
            'language=de-DE;formatRegion=en-US;PlainCaption=PlainCap-DE;NoCapCaption=NoCap-DE;MlCaption=MlDe;MlNoCaption=MlNoEn;' +
            'ModiCaption=ModNew-DE;CcCaption=CC-arg1031-gl1033;OnlyDECaption=OnlyDECap-DE;OnlyATCaption=OnlyATCap;' +
            'NoUnitCaption=NoUnitCap;InExtCaption=InExtCap-DE;LblMl=LmlDe;LblA=Alpha-DE;LblSib=Sib-DE;LblNone=NoneLbl;' +
            'RxCaption=RxCap-DE;LblExt=ExtLbl-DE;Oid=Report RepCap-DE;Lg=1031;Fc=PlainCap-DE;', Log.GetInnerXml());
    end;

    [Test]
    procedure NestedSaveAs_OuterNone_Inner1031_OuterStaysEnUS()
    begin
        StartTexts(1033, 1031, 0);
        AssertTexts(
            'language=en-US;formatRegion=en-US;PlainCaption=PlainCap;LblA=Alpha;Lg=1033;GLg=1033;', SaveOuter());
        Assert.AreEqual('Lg=1033;GLg=1033;', Log.GetAfterInner(), 'outer after the inner SaveAs');
        AssertTexts(
            'language=de-DE;formatRegion=en-US;PlainCaption=PlainCap-DE;NoCapCaption=NoCap-DE;MlCaption=MlDe;MlNoCaption=MlNoEn;' +
            'ModiCaption=ModNew-DE;CcCaption=CC-arg1031-gl1033;OnlyDECaption=OnlyDECap-DE;OnlyATCaption=OnlyATCap;' +
            'NoUnitCaption=NoUnitCap;InExtCaption=InExtCap-DE;LblMl=LmlDe;LblA=Alpha-DE;LblSib=Sib-DE;LblNone=NoneLbl;' +
            'RxCaption=RxCap-DE;LblExt=ExtLbl-DE;Oid=Report RepCap-DE;Lg=1031;Fc=PlainCap-DE;', Log.GetInnerXml());
    end;

    [Test]
    procedure NestedSaveAs_Outer1031_InnerNone_InnerTakesOuterLanguage()
    begin
        StartTexts(1033, 0, 0);
        Log.SetOuterLanguage(1031);
        AssertTexts(
            'language=de-DE;formatRegion=en-US;PlainCaption=PlainCap-DE;LblA=Alpha-DE;Lg=1031;GLg=1033;', SaveOuter());
        Assert.AreEqual('Lg=1031;GLg=1033;', Log.GetAfterInner(), 'outer after the inner SaveAs');
        AssertTexts(
            'language=de-DE;formatRegion=en-US;PlainCaption=PlainCap-DE;NoCapCaption=NoCap-DE;MlCaption=MlDe;MlNoCaption=MlNoEn;' +
            'ModiCaption=ModNew-DE;CcCaption=CC-arg1031-gl1033;OnlyDECaption=OnlyDECap-DE;OnlyATCaption=OnlyATCap;' +
            'NoUnitCaption=NoUnitCap;InExtCaption=InExtCap-DE;LblMl=LmlDe;LblA=Alpha-DE;LblSib=Sib-DE;LblNone=NoneLbl;' +
            'RxCaption=RxCap-DE;LblExt=ExtLbl-DE;Oid=Report RepCap-DE;Lg=1031;Fc=PlainCap-DE;', Log.GetInnerXml());
    end;

    // The report and company information blocks of the dataset (from BC 29 they carry captions): a report that holds a
    // language writes them as a session in that language does. The message shows both.
    [Test]
    procedure HeaderBlocks_HeldLanguage_EqualSessionLanguageRun()
    var
        Held: Text;
        Session: Text;
        Language: Integer;
        Languages: List of [Integer];
    begin
        Languages.Add(1031);
        Languages.Add(2057);
        Languages.Add(3079);
        foreach Language in Languages do begin
            StartTexts(1033, 0, 0);
            Held += Format(Language) + ': ' + HeaderBlocks(SaveTexts(Language)) + ' ';
            StartTexts(Language, 0, 0);
            Session += Format(Language) + ': ' + HeaderBlocks(SaveTexts(0)) + ' ';
            GlobalLanguage(1033);
        end;
        Assert.AreEqual(Session, Held, 'header blocks: expected the session-language run, actual the held-language run');
    end;

    local procedure StartTexts(SessionLanguage: Integer; InitLanguage: Integer; PreLanguage: Integer)
    var
        Row: Record "LT XS Text Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Setup(InitLanguage, PreLanguage);
        Log.NewCaptionExpression();
        GlobalLanguage(SessionLanguage);
    end;

    // VariableLanguage 0: the report variable's Language is not assigned.
    local procedure SaveTexts(VariableLanguage: Integer): Text
    var
        Rpt: Report "LT XS Text Report";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        if VariableLanguage <> 0 then
            Rpt.Language := VariableLanguage;
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        exit(Xml(TempBlob));
    end;

    local procedure SaveOuter(): Text
    var
        Rpt: Report "LT XS Text Outer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        exit(Xml(TempBlob));
    end;

    // The two root attributes, every label as name=text, and the columns Oid, Lg, GLg and Fc.
    local procedure AssertTexts(Expected: Text; Content: Text)
    var
        Root: XmlNode;
        DataItem: XmlNode;
        Nodes: XmlNodeList;
        Node: XmlNode;
        Actual: Text;
    begin
        Root := DatasetRoot(Content);
        Actual := 'language=' + AttributeOf(Root, 'language') + ';formatRegion=' + AttributeOf(Root, 'formatRegion') + ';';
        Root.SelectNodes('Labels/Label', Nodes);
        foreach Node in Nodes do
            Actual += AttributeOf(Node, 'name') + '=' + Node.AsXmlElement().InnerText() + ';';
        Root.SelectSingleNode('DataItems/DataItem', DataItem);
        DataItem.SelectNodes('Columns/Column', Nodes);
        foreach Node in Nodes do
            if AttributeOf(Node, 'name') in ['Oid', 'Lg', 'GLg', 'Fc'] then
                Actual += AttributeOf(Node, 'name') + '=' + Node.AsXmlElement().InnerText() + ';';
        Assert.AreEqual(Expected, Actual, 'Dataset');
    end;

    local procedure HeaderBlocks(Content: Text) Result: Text
    var
        Root: XmlNode;
        Block: XmlNode;
    begin
        Root := DatasetRoot(Content);
        Root.SelectSingleNode('BCReportInformation/ReportMetadata', Block);
        Result := Block.AsXmlElement().InnerXml();
        if Root.SelectSingleNode('BCReportInformation/CompanyMetadata', Block) then
            Result += Block.AsXmlElement().InnerXml();
    end;

    local procedure DatasetRoot(Content: Text) Root: XmlNode
    var
        Doc: XmlDocument;
    begin
        Assert.AreNotEqual('', Content, 'no dataset');
        if StrPos(Content, '?>') > 0 then
            Content := CopyStr(Content, StrPos(Content, '?>') + 2);
        XmlDocument.ReadFrom(Content, Doc);
        Doc.SelectSingleNode('/ReportDataSet', Root);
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
