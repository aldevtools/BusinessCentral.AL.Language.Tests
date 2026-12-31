// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-language-method
// Reports with translated captions and report labels, one row, and a log codeunit that sets the language they assign.
// tests/al-language/reports/language-start/TestReportLanguageTexts.al reads them. They live in this app because it ships
// both a de-DE and a de-AT translation file, and no en-GB unit for these objects.

// local object: the log belongs to the reports below and to their one test codeunit.
codeunit 65191 "LT XS Lang Log"
{
    SingleInstance = true;

    var
        InitLanguage: Integer;
        PreLanguage: Integer;
        MergerXml: Text;
        OuterLanguage: Integer;
        InnerXml: Text;
        AfterInner: Text;
        CaptionExpression: Text;

    // A CaptionClass expression of "LT XS Text Row" that no earlier run has resolved. BC keeps a resolved caption per
    // expression and language and does not call the resolver again for it.
    procedure NewCaptionExpression()
    begin
        CaptionExpression := '65195,' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    procedure GetCaptionExpression(): Text
    begin
        exit(CaptionExpression);
    end;

    procedure Setup(NewInitLanguage: Integer; NewPreLanguage: Integer)
    begin
        InitLanguage := NewInitLanguage;
        PreLanguage := NewPreLanguage;
        MergerXml := '';
        OuterLanguage := 0;
        InnerXml := '';
        AfterInner := '';
    end;

    // The language OnInitReport of "LT XS Text Outer" assigns; 0 for none.
    procedure SetOuterLanguage(NewOuterLanguage: Integer)
    begin
        OuterLanguage := NewOuterLanguage;
    end;

    procedure GetOuterLanguage(): Integer
    begin
        exit(OuterLanguage);
    end;

    // The dataset "LT XS Text Outer" saved of "LT XS Text Report" while it ran.
    procedure SetInnerXml(NewInnerXml: Text)
    begin
        InnerXml := NewInnerXml;
    end;

    procedure GetInnerXml(): Text
    begin
        exit(InnerXml);
    end;

    // What the outer report saw after the inner SaveAs.
    procedure SetAfterInner(NewAfterInner: Text)
    begin
        AfterInner := NewAfterInner;
    end;

    procedure GetAfterInner(): Text
    begin
        exit(AfterInner);
    end;

    procedure GetInitLanguage(): Integer
    begin
        exit(InitLanguage);
    end;

    procedure GetPreLanguage(): Integer
    begin
        exit(PreLanguage);
    end;

    // The XmlData the custom document merger got for "LT XS Lang Custom"; empty when it did not run.
    procedure GetMergerXml(): Text
    begin
        exit(MergerXml);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, OnCustomDocumentMergerEx, '', true, true)]
    local procedure OnMerge(ObjectID: Integer; ReportAction: Option SaveAsPdf,SaveAsWord,SaveAsExcel,Preview,Print,SaveAsHtml; ObjectPayload: JsonObject; var XmlData: InStream; LayoutData: InStream; var DocumentStream: OutStream; var IsHandled: Boolean)
    var
        Line: Text;
    begin
        if ObjectID <> Report::"LT XS Lang Custom" then
            exit;
        MergerXml := '';
        while not XmlData.EOS() do begin
            XmlData.ReadText(Line);
            MergerXml += Line;
        end;
        DocumentStream.WriteText('x');
        IsHandled := true;
    end;
}

// local object: the field caption has a unit in this app's translation files.
table 65192 "LT XS Lang Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Amt; Decimal)
        {
            Caption = 'AmtCap';
        }
    }
    keys
    {
        key(PK; Id) { }
    }
}

// local object: captions only, no labels block.
report 65190 "LT XS Lang Plain"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(R; "LT XS Lang Row")
        {
            column(Amt; Amt)
            {
                IncludeCaption = true;
            }
            column(Lg; CurrReport.Language) { }
        }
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

// local object: the FormatRegion property and a caption.
report 65191 "LT XS Lang Region"
{
    UsageCategory = None;
    UseRequestPage = false;
    FormatRegion = 'de-CH';

    dataset
    {
        dataitem(R; "LT XS Lang Row")
        {
            column(Amt; Amt)
            {
                IncludeCaption = true;
            }
            column(Lg; CurrReport.Language) { }
        }
    }

    trigger OnInitReport()
    begin
        if Log.GetInitLanguage() <> 0 then
            CurrReport.Language := Log.GetInitLanguage();
    end;

    var
        Log: Codeunit "LT XS Lang Log";
}

// local object: a caption and a labels block.
report 65193 "LT XS Lang Labels"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(R; "LT XS Lang Row")
        {
            column(Amt; Amt)
            {
                IncludeCaption = true;
            }
            column(Lg; CurrReport.Language) { }
        }
    }

    labels
    {
        LblA = 'Alpha';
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

// local object: a custom layout, so SaveAs as Pdf and Word hands the dataset to the merger event.
report 65194 "LT XS Lang Custom"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = Custom;

    dataset
    {
        dataitem(R; "LT XS Lang Row")
        {
            column(Amt; Amt)
            {
                IncludeCaption = true;
            }
            column(Lg; CurrReport.Language) { }
        }
    }

    rendering
    {
        layout(Custom)
        {
            Type = Custom;
            LayoutFile = './XsLangCustom.rlblayout';
            MimeType = 'application/x-ltxslang';
        }
    }

    labels
    {
        LblA = 'Alpha';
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
