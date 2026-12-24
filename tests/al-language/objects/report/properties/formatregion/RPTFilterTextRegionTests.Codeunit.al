// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getfilter-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-formatregion-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALTFixtureCleanup, ALT Universal (60000)
// Area: the text of a filter on a Date field read inside a report that has a format region (al-runner issue 11506).
//   Region: CurrReport.FormatRegion := in OnPreReport for 14 regions (es-ES_tradnl and de-AT after their CurrReport.Language) in a report started
//   by Run; the FormatRegion property de-DE, kept and replaced, and zz-ZZ in a report started by SaveAs. Reader: GetFilter, GetFilters, FieldRef.GetFilter.
//   Year: 2026, 2031, 2038, 2039, 2045, 2049 and a range, and a closing date with de-DE only, before and after the region is set, in OnAfterGetRecord and OnPostReport.
// Facts: the text of the date is the one Format(Date) gives at that moment: it follows the region and has a two-digit year from 2026 to 2049.
// Not measured: years before 1950 and after 2049, DateTime and Decimal filters, SetFilter reading such a text again.
// Probe: written against a local BC 28.5.54976.60484; every literal asserted below is what that tier produced.
// BC versions: 27, 28, 29

// local object: SingleInstance log that hands the region to the report and takes the texts back; the reports cannot return them
codeunit 90005 "RPT FilterText Region Log"
{
    SingleInstance = true;

    var
        Region: Text;
        LanguageId: Integer;
        ClosingDates: Boolean;
        Lines: List of [Text];

    procedure Start(NewLanguageId: Integer; NewRegion: Text)
    begin
        LanguageId := NewLanguageId;
        Region := NewRegion;
        ClosingDates := false;
        Clear(Lines);
    end;

    // The report then reads the filter text of a closing date in place of the other days.
    procedure UseClosingDate()
    begin
        ClosingDates := true;
    end;

    procedure GetRegion(): Text
    begin
        exit(Region);
    end;

    procedure GetLanguageId(): Integer
    begin
        exit(LanguageId);
    end;

    procedure GetLines(): List of [Text]
    begin
        exit(Lines);
    end;

    // One line: the filter text of each day, whether each is the text of Format, GetFilters and FieldRef.GetFilter of a range.
    procedure AddFilterTexts(Moment: Text)
    var
        ALTUniversal: Record "ALT Universal";
        RecRef: RecordRef;
        Days: List of [Date];
        Day: Date;
        Line: Text;
        OtherThanFormat: Integer;
    begin
        if ClosingDates then begin
            ALTUniversal.SetRange("Date Field", ClosingDate(20390305D));
            Lines.Add(Moment + ': ' + ALTUniversal.GetFilter("Date Field") + ' Format ' + Format(ClosingDate(20390305D)));
            exit;
        end;
        Days.AddRange(20260305D, 20310305D, 20380305D, 20390305D, 20450305D, 20490305D);
        Line := Moment + ':';
        foreach Day in Days do begin
            ALTUniversal.SetRange("Date Field", Day);
            Line += ' ' + ALTUniversal.GetFilter("Date Field");
            if ALTUniversal.GetFilter("Date Field") <> Format(Day) then
                OtherThanFormat += 1;
        end;
        if OtherThanFormat = 0 then
            Line += ' as Format'
        else
            Line += ' not as Format';
        ALTUniversal.SetRange("Date Field", 20390305D, 20490305D);
        RecRef.GetTable(ALTUniversal);
        Line += ' | ' + ALTUniversal.GetFilters() + ' | ' + RecRef.Field(ALTUniversal.FieldNo("Date Field")).GetFilter();
        Lines.Add(Line);
    end;
}

// local object: the report sets CurrReport.FormatRegion, the statement under test
report 90006 "RPT FilterText Region Setter"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                Log.AddFilterTexts('row');
            end;
        }
    }

    var
        Log: Codeunit "RPT FilterText Region Log";

    trigger OnPreReport()
    begin
        Log.AddFilterTexts('before');
        if Log.GetLanguageId() <> 0 then
            CurrReport.Language := Log.GetLanguageId();
        CurrReport.FormatRegion := Log.GetRegion();
        Log.AddFilterTexts('after');
    end;

    trigger OnPostReport()
    begin
        Log.AddFilterTexts('post');
    end;
}

// local object: the property FormatRegion of the report is under test
report 90007 "RPT FilterText Region Prop"
{
    FormatRegion = 'de-DE';
    UseRequestPage = false;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.AddFilterTexts('row');
            end;
        }
    }

    var
        Log: Codeunit "RPT FilterText Region Log";

    trigger OnInitReport()
    begin
        Log.AddFilterTexts('init');
    end;

    trigger OnPreReport()
    begin
        Log.AddFilterTexts('before');
        if Log.GetRegion() <> '' then begin
            CurrReport.FormatRegion := Log.GetRegion();
            Log.AddFilterTexts('after');
        end;
    end;
}

// local object: the property FormatRegion with a region no culture has is under test
report 90009 "RPT FilterText Region Zz"
{
    FormatRegion = 'zz-ZZ';
    UseRequestPage = false;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.AddFilterTexts('row');
            end;
        }
    }

    var
        Log: Codeunit "RPT FilterText Region Log";

    trigger OnInitReport()
    begin
        Log.AddFilterTexts('init');
    end;

    trigger OnPreReport()
    begin
        Log.AddFilterTexts('before');
    end;
}

codeunit 90008 "RPT FilterText Region Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "RPT FilterText Region Log";

    local procedure Initialize()
    var
        ALTFixtureCleanup: Codeunit ALTFixtureCleanup;
    begin
        ALTFixtureCleanup.Initialize();
        Log.Start(0, '');
    end;

    local procedure ObserveLines()
    var
        Line: Text;
    begin
        foreach Line in Log.GetLines() do
            Observer.Observe(Line.Substring(1, Line.IndexOf(':') - 1), Line.Substring(Line.IndexOf(':') + 2));
    end;

    local procedure RunSetter(LanguageId: Integer; Region: Text)
    begin
        Log.Start(LanguageId, Region);
        Report.Run(Report::"RPT FilterText Region Setter");
        ObserveLines();
    end;

    local procedure SaveProperty(ReportId: Integer; Region: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        Log.Start(0, Region);
        TempBlob.CreateOutStream(OutStr);
        Report.SaveAs(ReportId, '', ReportFormat::Xml, OutStr);
        ObserveLines();
    end;

    [Test]
    procedure Report_FormatRegionSetDeDE_DateFilterText_AsFormat()
    begin
        Initialize();
        RunSetter(0, 'de-DE');
        Observer.Expect('before', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('after', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Expect('row', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Expect('post', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetFrFR_DateFilterText_AsFormat()
    begin
        Initialize();
        RunSetter(0, 'fr-FR');
        Observer.Expect('before', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('after', '05/03/26 05/03/31 05/03/38 05/03/39 05/03/45 05/03/49 as Format | Date Field: 05/03/39..05/03/49 | 05/03/39..05/03/49');
        Observer.Expect('row', '05/03/26 05/03/31 05/03/38 05/03/39 05/03/45 05/03/49 as Format | Date Field: 05/03/39..05/03/49 | 05/03/39..05/03/49');
        Observer.Expect('post', '05/03/26 05/03/31 05/03/38 05/03/39 05/03/45 05/03/49 as Format | Date Field: 05/03/39..05/03/49 | 05/03/39..05/03/49');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetEnGB_DateFilterText_AsFormat()
    begin
        Initialize();
        RunSetter(0, 'en-GB');
        Observer.Expect('before', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('after', '05/03/26 05/03/31 05/03/38 05/03/39 05/03/45 05/03/49 as Format | Date Field: 05/03/39..05/03/49 | 05/03/39..05/03/49');
        Observer.Expect('row', '05/03/26 05/03/31 05/03/38 05/03/39 05/03/45 05/03/49 as Format | Date Field: 05/03/39..05/03/49 | 05/03/39..05/03/49');
        Observer.Expect('post', '05/03/26 05/03/31 05/03/38 05/03/39 05/03/45 05/03/49 as Format | Date Field: 05/03/39..05/03/49 | 05/03/39..05/03/49');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetEnUS_DateFilterText_AsFormat()
    begin
        Initialize();
        RunSetter(0, 'en-US');
        Observer.Expect('before', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('after', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('row', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('post', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetJaJP_DateFilterText_AsFormat()
    begin
        Initialize();
        RunSetter(0, 'ja-JP');
        Observer.Expect('before', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('after', '26/03/05 31/03/05 38/03/05 39/03/05 45/03/05 49/03/05 as Format | Date Field: 39/03/05..49/03/05 | 39/03/05..49/03/05');
        Observer.Expect('row', '26/03/05 31/03/05 38/03/05 39/03/05 45/03/05 49/03/05 as Format | Date Field: 39/03/05..49/03/05 | 39/03/05..49/03/05');
        Observer.Expect('post', '26/03/05 31/03/05 38/03/05 39/03/05 45/03/05 49/03/05 as Format | Date Field: 39/03/05..49/03/05 | 39/03/05..49/03/05');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetSvSE_DateFilterText_AsFormat()
    begin
        Initialize();
        RunSetter(0, 'sv-SE');
        Observer.Expect('before', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('after', '26-03-05 31-03-05 38-03-05 39-03-05 45-03-05 49-03-05 as Format | Date Field: 39-03-05..49-03-05 | 39-03-05..49-03-05');
        Observer.Expect('row', '26-03-05 31-03-05 38-03-05 39-03-05 45-03-05 49-03-05 as Format | Date Field: 39-03-05..49-03-05 | 39-03-05..49-03-05');
        Observer.Expect('post', '26-03-05 31-03-05 38-03-05 39-03-05 45-03-05 49-03-05 as Format | Date Field: 39-03-05..49-03-05 | 39-03-05..49-03-05');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetDaDK_DateFilterText_AsFormat()
    begin
        Initialize();
        RunSetter(0, 'da-DK');
        Observer.Expect('before', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('after', '05-03-26 05-03-31 05-03-38 05-03-39 05-03-45 05-03-49 as Format | Date Field: 05-03-39..05-03-49 | 05-03-39..05-03-49');
        Observer.Expect('row', '05-03-26 05-03-31 05-03-38 05-03-39 05-03-45 05-03-49 as Format | Date Field: 05-03-39..05-03-49 | 05-03-39..05-03-49');
        Observer.Expect('post', '05-03-26 05-03-31 05-03-38 05-03-39 05-03-45 05-03-49 as Format | Date Field: 05-03-39..05-03-49 | 05-03-39..05-03-49');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetNlNL_DateFilterText_AsFormat()
    begin
        Initialize();
        RunSetter(0, 'nl-NL');
        Observer.Expect('before', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('after', '05-03-26 05-03-31 05-03-38 05-03-39 05-03-45 05-03-49 as Format | Date Field: 05-03-39..05-03-49 | 05-03-39..05-03-49');
        Observer.Expect('row', '05-03-26 05-03-31 05-03-38 05-03-39 05-03-45 05-03-49 as Format | Date Field: 05-03-39..05-03-49 | 05-03-39..05-03-49');
        Observer.Expect('post', '05-03-26 05-03-31 05-03-38 05-03-39 05-03-45 05-03-49 as Format | Date Field: 05-03-39..05-03-49 | 05-03-39..05-03-49');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetDeCH_DateFilterText_AsFormat()
    begin
        Initialize();
        RunSetter(0, 'de-CH');
        Observer.Expect('before', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('after', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Expect('row', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Expect('post', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetItIT_DateFilterText_AsFormat()
    begin
        Initialize();
        RunSetter(0, 'it-IT');
        Observer.Expect('before', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('after', '05/03/26 05/03/31 05/03/38 05/03/39 05/03/45 05/03/49 as Format | Date Field: 05/03/39..05/03/49 | 05/03/39..05/03/49');
        Observer.Expect('row', '05/03/26 05/03/31 05/03/38 05/03/39 05/03/45 05/03/49 as Format | Date Field: 05/03/39..05/03/49 | 05/03/39..05/03/49');
        Observer.Expect('post', '05/03/26 05/03/31 05/03/38 05/03/39 05/03/45 05/03/49 as Format | Date Field: 05/03/39..05/03/49 | 05/03/39..05/03/49');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetEsES_DateFilterText_AsFormat()
    begin
        Initialize();
        RunSetter(0, 'es-ES');
        Observer.Expect('before', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('after', '05/03/26 05/03/31 05/03/38 05/03/39 05/03/45 05/03/49 as Format | Date Field: 05/03/39..05/03/49 | 05/03/39..05/03/49');
        Observer.Expect('row', '05/03/26 05/03/31 05/03/38 05/03/39 05/03/45 05/03/49 as Format | Date Field: 05/03/39..05/03/49 | 05/03/39..05/03/49');
        Observer.Expect('post', '05/03/26 05/03/31 05/03/38 05/03/39 05/03/45 05/03/49 as Format | Date Field: 05/03/39..05/03/49 | 05/03/39..05/03/49');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetNbNO_DateFilterText_AsFormat()
    begin
        Initialize();
        RunSetter(0, 'nb-NO');
        Observer.Expect('before', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('after', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Expect('row', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Expect('post', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetEsESTradnl_DateFilterText_AsFormat()
    begin
        Initialize();
        RunSetter(1034, 'es-ES_tradnl');
        Observer.Expect('before', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('after', '05/03/26 05/03/31 05/03/38 05/03/39 05/03/45 05/03/49 as Format | Date Field: 05/03/39..05/03/49 | 05/03/39..05/03/49');
        Observer.Expect('row', '05/03/26 05/03/31 05/03/38 05/03/39 05/03/45 05/03/49 as Format | Date Field: 05/03/39..05/03/49 | 05/03/39..05/03/49');
        Observer.Expect('post', '05/03/26 05/03/31 05/03/38 05/03/39 05/03/45 05/03/49 as Format | Date Field: 05/03/39..05/03/49 | 05/03/39..05/03/49');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetDeAT_DateFilterText_AsFormat()
    begin
        Initialize();
        RunSetter(3079, 'de-AT');
        Observer.Expect('before', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('after', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Expect('row', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Expect('post', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionPropertyDeDE_DateFilterText_AsFormat()
    begin
        Initialize();
        SaveProperty(Report::"RPT FilterText Region Prop", '');
        Observer.Expect('init', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('before', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Expect('row', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionPropertyDeDEReplacedBySvSE_DateFilterText_AsFormat()
    begin
        Initialize();
        SaveProperty(Report::"RPT FilterText Region Prop", 'sv-SE');
        Observer.Expect('init', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('before', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Expect('after', '26-03-05 31-03-05 38-03-05 39-03-05 45-03-05 49-03-05 as Format | Date Field: 39-03-05..49-03-05 | 39-03-05..49-03-05');
        Observer.Expect('row', '26-03-05 31-03-05 38-03-05 39-03-05 45-03-05 49-03-05 as Format | Date Field: 39-03-05..49-03-05 | 39-03-05..49-03-05');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionPropertyZzZZ_DateFilterText_AsFormat()
    begin
        Initialize();
        SaveProperty(Report::"RPT FilterText Region Zz", '');
        Observer.Expect('init', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('before', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('row', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetDeDE_ClosingDateFilterText_AsFormat()
    begin
        Initialize();
        Log.Start(0, 'de-DE');
        Log.UseClosingDate();
        Report.Run(Report::"RPT FilterText Region Setter");
        ObserveLines();
        Observer.Expect('before', 'C03/05/39 Format C03/05/39');
        Observer.Expect('after', 'C05.03.39 Format C05.03.39');
        Observer.Expect('row', 'C05.03.39 Format C05.03.39');
        Observer.Expect('post', 'C05.03.39 Format C05.03.39');
        Observer.Verify();
    end;
}
