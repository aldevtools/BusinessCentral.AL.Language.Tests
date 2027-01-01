// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-language-property
// Scope: in-scope
// Fixtures used: Assert (60021); Temp Blob (System Application); codeunit "Reporting Triggers"; own report and codeunits 59776, 59777 and 59790.
// local object: the report records the order of its triggers and of OnDocumentReady, and the texts Format writes in them.
// Probe (al-runner issue 12627): Report.SaveAs with ReportFormat::Xml of a report that sets Language or FormatRegion in OnInitReport.
// Observed (BC 28.5): the order is OnInitReport, OnPreReport, OnPreDataItem, OnDocumentReady, OnPostReport in every cell. The subscriber
//   reads the language of the session, not the language of the report. Format follows FormatRegion and not CurrReport.Language.
// Not measured: other save formats, a request page, a report started by Run.
// BC versions: 27, 28, 29

codeunit 59776 "LT RXE Order Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        Language: Integer;
        Region: Text;

    procedure Add(L: Text)
    begin
        Lines += L + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Lines;
        Lines := '';
    end;

    procedure Want(NewLanguage: Integer; NewRegion: Text)
    begin
        Language := NewLanguage;
        Region := NewRegion;
        Lines := '';
    end;

    procedure WantLanguage(): Integer
    begin
        exit(Language);
    end;

    procedure WantRegion(): Text
    begin
        exit(Region);
    end;
}

codeunit 59777 "LT RXE Ready Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentReady', '', false, false)]
    local procedure OnReady(ObjectId: Integer; ObjectPayload: JsonObject; DocumentStream: InStream; var TargetStream: OutStream; var Success: Boolean)
    var
        Log: Codeunit "LT RXE Order Log";
    begin
        if ObjectId = Report::"LT RXE Order" then
            Log.Add('Ready[' + Format(1234.5) + ' ' + Format(DMY2Date(3, 5, 2024)) + ' lang=' + Format(GlobalLanguage()) + ']');
    end;
}

report 59778 "LT RXE Order"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Num; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(N; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('PreItem');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('Init');
        if Log.WantLanguage() <> 0 then
            CurrReport.Language(Log.WantLanguage());
        if Log.WantRegion() <> '' then
            CurrReport.FormatRegion(Log.WantRegion());
    end;

    trigger OnPreReport()
    begin
        Log.Add('PreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('PostReport[' + Format(1234.5) + ' lang=' + Format(GlobalLanguage()) + ']');
    end;

    var
        Log: Codeunit "LT RXE Order Log";
}

codeunit 59790 "LT RXE Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT RXE Order Log";
        EnUs: Label 'Init;PreReport;PreItem;Ready[1,234.5 05/03/24 lang=1033];PostReport[1,234.5 lang=1033];', Locked = true;
        DeDe: Label 'Init;PreReport;PreItem;Ready[1.234,5 03.05.24 lang=1033];PostReport[1.234,5 lang=1033];', Locked = true;
        FrFr: Label 'Init;PreReport;PreItem;Ready[1 234,5 03/05/24 lang=1033];PostReport[1 234,5 lang=1033];', Locked = true;
        DaDk: Label 'Init;PreReport;PreItem;Ready[1.234,5 03-05-24 lang=1033];PostReport[1.234,5 lang=1033];', Locked = true;
        EnGb: Label 'Init;PreReport;PreItem;Ready[1,234.5 03/05/24 lang=1033];PostReport[1,234.5 lang=1033];', Locked = true;
        JaJp: Label 'Init;PreReport;PreItem;Ready[1,234.5 24/05/03 lang=1033];PostReport[1,234.5 lang=1033];', Locked = true;
        Session1036: Label 'Init;PreReport;PreItem;Ready[1,234.5 05/03/24 lang=1036];PostReport[1,234.5 lang=1036];', Locked = true;

    local procedure One(Language: Integer; Region: Text; Instance: Boolean): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Rep: Report "LT RXE Order";
        OutStr: OutStream;
    begin
        Log.Want(Language, Region);
        TempBlob.CreateOutStream(OutStr);
        if Instance then
            Rep.SaveAs('', ReportFormat::Xml, OutStr)
        else
            Report.SaveAs(Report::"LT RXE Order", '', ReportFormat::Xml, OutStr);
        exit(Log.Take());
    end;

    local procedure Languages(Instance: Boolean)
    begin
        Assert.AreEqual(EnUs, One(0, '', Instance), 'no language set');
        Assert.AreEqual(EnUs, One(1031, '', Instance), '1031');
        Assert.AreEqual(EnUs, One(1036, '', Instance), '1036');
        Assert.AreEqual(EnUs, One(1030, '', Instance), '1030');
        Assert.AreEqual(EnUs, One(1044, '', Instance), '1044');
        Assert.AreEqual(EnUs, One(1053, '', Instance), '1053');
        Assert.AreEqual(EnUs, One(2055, '', Instance), '2055');
        Assert.AreEqual(EnUs, One(1041, '', Instance), '1041');
    end;

    local procedure Regions(Instance: Boolean)
    begin
        Assert.AreEqual(DeDe, One(0, 'de-DE', Instance), 'de-DE');
        Assert.AreEqual(FrFr, One(0, 'fr-FR', Instance), 'fr-FR');
        Assert.AreEqual(DaDk, One(0, 'da-DK', Instance), 'da-DK');
        Assert.AreEqual(EnGb, One(0, 'en-GB', Instance), 'en-GB');
        Assert.AreEqual(JaJp, One(0, 'ja-JP', Instance), 'ja-JP');
        Assert.AreEqual(DaDk, One(1036, 'da-DK', Instance), '1036 with da-DK');
    end;

    [Test]
    procedure StaticSaveAsWithReportLanguage()
    begin
        Languages(false);
    end;

    [Test]
    procedure StaticSaveAsWithFormatRegion()
    begin
        Regions(false);
    end;

    [Test]
    procedure VariableSaveAsWithReportLanguage()
    begin
        Languages(true);
    end;

    [Test]
    procedure VariableSaveAsWithFormatRegion()
    begin
        Regions(true);
    end;

    [Test]
    procedure SessionLanguage1036()
    var
        Old: Integer;
        Plain: Text;
        WithReportLanguage: Text;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1036);
        Plain := One(0, '', false);
        WithReportLanguage := One(1030, '', false);
        GlobalLanguage(Old);
        Assert.AreEqual(Session1036, Plain, 'session 1036');
        Assert.AreEqual(Session1036, WithReportLanguage, 'session 1036, report 1030');
    end;
}
