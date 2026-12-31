// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Reports for tests/al-language/reports/language-start/TestReportLanguageUnits.al. Their captions and labels have
// translation units in different sets of files: en-US, en-GB and de-DE. The de-AT file has units for PlainCap, CcCap,
// Alpha and RepCap.

// local object: the log belongs to the reports below and to their one test codeunit. Its subscriber takes the dataset
// the custom document merger gets.
codeunit 65224 "LT XS Unit Log"
{
    SingleInstance = true;

    var
        InitLanguage: Integer;
        PreLanguage: Integer;
        MergerXml: Text;

    procedure Setup(NewInitLanguage: Integer; NewPreLanguage: Integer)
    begin
        InitLanguage := NewInitLanguage;
        PreLanguage := NewPreLanguage;
        MergerXml := '';
    end;

    procedure GetInitLanguage(): Integer
    begin
        exit(InitLanguage);
    end;

    procedure GetPreLanguage(): Integer
    begin
        exit(PreLanguage);
    end;

    procedure GetMergerXml(): Text
    begin
        exit(MergerXml);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, OnCustomDocumentMergerEx, '', true, true)]
    local procedure OnMerge(ObjectID: Integer; ReportAction: Option SaveAsPdf,SaveAsWord,SaveAsExcel,Preview,Print,SaveAsHtml; ObjectPayload: JsonObject; var XmlData: InStream; LayoutData: InStream; var DocumentStream: OutStream; var IsHandled: Boolean)
    var
        Line: Text;
    begin
        if ObjectID <> Report::"LT XS Source Report" then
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

// local object: the sources of the captions below. The resolver of CaptionClass area 65195 is "LT XS Text Subscriber".
table 65197 "LT XS Unit Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Plain; Integer) { Caption = 'PlainCap'; }
        field(3; Cc; Integer)
        {
            Caption = 'CcCap';
            // An expression of its own: a caption another test resolved is not reused here, and the other way round.
            CaptionClass = '65195,units';
        }
        field(4; Amt; Decimal) { Caption = 'AmtCap'; }
        field(5; N0; Integer) { Caption = 'N0Cap'; }
        field(6; U1; Integer) { Caption = 'U1Cap'; }
        field(7; B; Integer) { Caption = 'BCap'; }
        field(8; G; Integer) { Caption = 'GCap'; }
        field(9; D1; Integer) { Caption = 'D1Cap'; }
        field(10; DU; Integer) { Caption = 'DUCap'; }
    }
    keys
    {
        key(PK; Id) { }
    }
}

// local object: units in en-US only (U1, the report caption), en-US and en-GB (B), en-GB only (G), de-DE only (D1),
// en-US and de-DE (DU) and in no file (N0).
report 65197 "LT XS Unit Report"
{
    UsageCategory = None;
    UseRequestPage = false;
    Caption = 'TxtCap';

    dataset
    {
        dataitem(R; "LT XS Unit Row")
        {
            column(N0; N0) { IncludeCaption = true; }
            column(U1; U1) { IncludeCaption = true; }
            column(B; B) { IncludeCaption = true; }
            column(G; G) { IncludeCaption = true; }
            column(D1; D1) { IncludeCaption = true; }
            column(DU; DU) { IncludeCaption = true; }
            column(Oid; CurrReport.ObjectId(true)) { }
            column(Lg; CurrReport.Language) { }
        }
    }

    labels
    {
        LblN0 = 'N0Lbl';
        LblU1 = 'U1Lbl';
        LblB = 'BLbl';
        LblG = 'GLbl';
        LblD1 = 'D1Lbl';
        LblDU = 'DULbl';
    }
}

// local object: captions, a label, the report caption, ObjectId(true) and FieldCaption; a custom layout, so SaveAs as
// Pdf hands the dataset to the merger event.
report 65198 "LT XS Source Report"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = Custom;
    Caption = 'RepCap';

    dataset
    {
        dataitem(R; "LT XS Unit Row")
        {
            column(Plain; Plain) { IncludeCaption = true; }
            column(Cc; Cc) { IncludeCaption = true; }
            column(Amt; Amt) { }
            column(Oid; CurrReport.ObjectId(true)) { }
            column(Fc; FieldCaption(Plain)) { }
            column(Lg; CurrReport.Language) { }
            column(GLg; GlobalLanguage()) { }
        }
    }

    rendering
    {
        layout(Custom)
        {
            Type = Custom;
            LayoutFile = './XsUnitCustom.rlblayout';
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
        Log: Codeunit "LT XS Unit Log";
}

// local object: the same sources with a FormatRegion property.
report 65224 "LT XS Source Region"
{
    UsageCategory = None;
    UseRequestPage = false;
    Caption = 'RepCap';
    FormatRegion = 'de-DE';

    dataset
    {
        dataitem(R; "LT XS Unit Row")
        {
            column(Plain; Plain) { IncludeCaption = true; }
            column(Cc; Cc) { IncludeCaption = true; }
            column(Amt; Amt) { }
            column(Oid; CurrReport.ObjectId(true)) { }
            column(Fc; FieldCaption(Plain)) { }
            column(Lg; CurrReport.Language) { }
            column(GLg; GlobalLanguage()) { }
        }
    }

    labels
    {
        LblA = 'Alpha';
    }

    trigger OnPreReport()
    begin
        if Log.GetPreLanguage() <> 0 then
            CurrReport.Language := Log.GetPreLanguage();
    end;

    var
        Log: Codeunit "LT XS Unit Log";
}

// local object: no caption of its own; the extension below adds the only IncludeCaption column.
report 65225 "LT XS Ext Caption"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(R; "LT XS Unit Row")
        {
            column(Id; Id) { }
            column(Lg; CurrReport.Language) { }
        }
    }
}

// local object: an IncludeCaption column over a field with a CaptionClass.
reportextension 65225 "LT XS Ext Caption Ext" extends "LT XS Ext Caption"
{
    dataset
    {
        add(R)
        {
            column(Cc; Cc) { IncludeCaption = true; }
        }
    }
}
