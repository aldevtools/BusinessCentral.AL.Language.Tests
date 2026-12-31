// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Reports whose IncludeCaption captions, labels and caption texts come from every source that a report language can
// change. tests/al-language/reports/language-start/TestReportLanguageTexts.al reads them. OnInitReport and OnPreReport
// take their language from "LT XS Lang Log". The unit of OnlyDE and of label LblSib is only in the de-DE file, the unit
// of OnlyAT only in the de-AT file; NoUnit and LblNone have no unit.

// local object: the sources of the IncludeCaption captions.
table 65195 "LT XS Text Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Plain; Integer) { Caption = 'PlainCap'; }
        field(3; NoCap; Integer) { }
        field(4; Ml; Integer) { CaptionML = ENU = 'MlEn', DEU = 'MlDe'; }
        field(5; MlNo; Integer) { CaptionML = ENU = 'MlNoEn'; }
        field(6; Modi; Integer) { Caption = 'ModBase'; }
        field(7; Cc; Integer)
        {
            Caption = 'CcCap';
            CaptionClass = CaptionExpression();
        }
        field(8; Rx; Integer) { Caption = 'RxCap'; }
        field(9; OnlyDE; Integer) { Caption = 'OnlyDECap'; }
        field(10; OnlyAT; Integer) { Caption = 'OnlyATCap'; }
        field(13; NoUnit; Integer) { Caption = 'NoUnitCap'; }
    }
    keys
    {
        key(PK; Id) { }
    }

    // The expression the test set, so that no caption another test resolved is reused.
    procedure CaptionExpression(): Text
    var
        Log: Codeunit "LT XS Lang Log";
    begin
        exit(Log.GetCaptionExpression());
    end;
}

// local object: a table extension field and a modified caption.
tableextension 65195 "LT XS Text Row Ext" extends "LT XS Text Row"
{
    fields
    {
        field(65195; InExt; Integer) { Caption = 'InExtCap'; }
        modify(Modi) { Caption = 'ModNew'; }
    }
}

// local object: captions, labels, the report caption and FieldCaption.
report 65195 "LT XS Text Report"
{
    UsageCategory = None;
    UseRequestPage = false;
    Caption = 'RepCap';

    dataset
    {
        dataitem(R; "LT XS Text Row")
        {
            column(Plain; Plain) { IncludeCaption = true; }
            column(NoCap; NoCap) { IncludeCaption = true; }
            column(Ml; Ml) { IncludeCaption = true; }
            column(MlNo; MlNo) { IncludeCaption = true; }
            column(Modi; Modi) { IncludeCaption = true; }
            column(Cc; Cc) { IncludeCaption = true; }
            column(OnlyDE; OnlyDE) { IncludeCaption = true; }
            column(OnlyAT; OnlyAT) { IncludeCaption = true; }
            column(NoUnit; NoUnit) { IncludeCaption = true; }
            column(InExt; InExt) { IncludeCaption = true; }
            column(Oid; CurrReport.ObjectId(true)) { }
            column(Lg; CurrReport.Language) { }
            column(Fc; FieldCaption(Plain)) { }
        }
    }

    labels
    {
        LblA = 'Alpha';
        LblSib = 'Sib';
        LblNone = 'NoneLbl';
        // No ";" after this form: the AL compiler rejects it.
        label(LblMl; ENU = 'LmlEn', DEU = 'LmlDe')
    }

    trigger OnInitReport()
    begin
        if Log.GetInitLanguage() <> 0 then
            CurrReport.Language := Log.GetInitLanguage();
    end;

    trigger OnPreReport()
    begin
        if Log.GetPreLanguage() <> 0 then
            CurrReport.Language := Log.GetPreLanguage();
    end;

    var
        Log: Codeunit "LT XS Lang Log";
}

// local object: a report extension column and label.
reportextension 65195 "LT XS Text Report Ext" extends "LT XS Text Report"
{
    dataset
    {
        add(R)
        {
            column(Rx; Rx) { IncludeCaption = true; }
        }
    }

    labels
    {
        LblExt = 'ExtLbl';
    }
}

// local object: saves "LT XS Text Report" while it runs.
report 65196 "LT XS Text Outer"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(R; "LT XS Text Row")
        {
            column(Plain; Plain) { IncludeCaption = true; }
            column(Lg; CurrReport.Language) { }
            column(GLg; GlobalLanguage()) { }
        }
    }

    labels
    {
        LblA = 'Alpha';
    }

    trigger OnInitReport()
    begin
        if Log.GetOuterLanguage() <> 0 then
            CurrReport.Language := Log.GetOuterLanguage();
    end;

    trigger OnPreReport()
    begin
        Texts.SaveInner();
        Log.SetAfterInner('Lg=' + Format(CurrReport.Language) + ';GLg=' + Format(GlobalLanguage()) + ';');
    end;

    var
        Log: Codeunit "LT XS Lang Log";
        Texts: Codeunit "LT XS Text Subscriber";
}

// local object: the CaptionClass resolver for area 65195, and the inner SaveAs of the outer report.
codeunit 65195 "LT XS Text Subscriber"
{
    procedure SaveInner()
    var
        Log: Codeunit "LT XS Lang Log";
        TempBlob: Codeunit "Temp Blob";
        Rpt: Report "LT XS Text Report";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        Rpt.SaveAs('', ReportFormat::Xml, OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line;
        end;
        Log.SetInnerXml(Result);
    end;

    // The caption shows the Language the resolver got and the GlobalLanguage() inside the resolver.
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", OnResolveCaptionClass, '', true, true)]
    local procedure OnResolveCaptionClass(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    begin
        if CaptionArea <> '65195' then
            exit;
        Caption := 'CC-arg' + Format(Language) + '-gl' + Format(GlobalLanguage());
        Resolved := true;
    end;
}
