// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getfilter-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-formatregion-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALTFixtureCleanup, ALT Universal (60000)
// Area: the text of a filter on a Date field read inside a report that has a format region (al-runner issue 11506).
//   Region: CurrReport.FormatRegion := in OnPreReport for 14 regions (es-ES_tradnl and de-AT after their CurrReport.Language) in a report started
//   by Run, de-DE also in a SaveAs; the FormatRegion property de-DE, kept and replaced, and zz-ZZ in a SaveAs, de-DE also in a report started by
//   Run; the FormatRegion de-DE of a report variable before its SaveAs.
//   Reader: GetFilter, GetFilters, FieldRef.GetFilter; with de-DE and sv-SE also Query.GetFilter and the error texts of FindFirst and GetRangeMin;
//   the request page and the parameters text of RunRequestPage after SetTableView, with the property de-DE and without a region.
//   Reading back: the text given to SetFilter of a record, a FieldRef and a query in the 14 regions, and to SetView with de-DE and sv-SE.
//   A request page handler gives the text back to SetFilter, with the property de-DE and fr-FR.
//   Year: 1950 (reading back only), 2026, 2031, 2038, 2039, 2045, 2049 and a range, and a closing date with de-DE and, after CurrReport.Language := 1034, es-ES_tradnl, before and after the region
//   is set, in OnAfterGetRecord and OnPostReport.
// Facts: the text of the date is the one Format(Date) gives at that moment: it follows the region and has a two-digit year from 2026 to 2049.
//   SetFilter and SetView read a text in the order of the region, so each text gives its day again. A filter of SetTableView stays in force in a
//   report with a region. The parameters text of RunRequestPage holds the date as yyyy-mm-dd.
// Not measured: the text of years before 1950 and after 2049, the text of DateTime and Decimal filters, dates typed in another form than the region's.
// Probe: written against a local BC 28.5.54976.60484; every literal asserted below is what that tier produced.
// BC versions: 27, 28, 29

// local object: SingleInstance log that hands the region to the report and takes the texts back; the reports cannot return them
codeunit 90005 "RPT FilterText Region Log"
{
    SingleInstance = true;

    var
        Region: Text;
        LanguageId: Integer;
        Cells: Option Texts,ClosingDate,ReadBack,OtherReaders,ViewText;
        Lines: List of [Text];

    procedure Start(NewLanguageId: Integer; NewRegion: Text)
    begin
        LanguageId := NewLanguageId;
        Region := NewRegion;
        Cells := Cells::Texts;
        Clear(Lines);
    end;

    // What the report logs at each moment in place of the filter texts of the days: ClosingDate, ReadBack, OtherReaders or ViewText.
    procedure UseCells(NewCells: Option Texts,ClosingDate,ReadBack,OtherReaders,ViewText)
    begin
        Cells := NewCells;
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

    procedure Add(Name: Text; Value: Text)
    begin
        Lines.Add(Name + ': ' + Value);
    end;

    procedure AddCells(Moment: Text)
    begin
        case Cells of
            Cells::Texts:
                AddFilterTexts(Moment);
            Cells::ClosingDate:
                AddClosingDateText(Moment);
            Cells::ReadBack:
                AddReadBack(Moment);
            Cells::OtherReaders:
                AddOtherReaders(Moment);
            Cells::ViewText:
                AddViewText(Moment);
        end;
    end;

    local procedure AddClosingDateText(Moment: Text)
    var
        ALTUniversal: Record "ALT Universal";
    begin
        ALTUniversal.SetRange("Date Field", ClosingDate(20390305D));
        Add(Moment, ALTUniversal.GetFilter("Date Field") + ' Format ' + Format(ClosingDate(20390305D)));
    end;

    // The filter text of a day, and of a range from it to the end of its month, given to the SetFilter of a record, a FieldRef and a query
    // again: how many of the days they then hold.
    local procedure AddReadBack(Moment: Text)
    var
        ALTUniversal: Record "ALT Universal";
        Other: Record "ALT Universal";
        RecRef: RecordRef;
        Rows: Query "RPT FilterText Region Rows";
        Days: List of [Date];
        Day: Date;
        Record: Integer;
        Range: Integer;
        FieldRefs: Integer;
        Queries: Integer;
    begin
        Days.AddRange(19500305D, 20260305D, 20260315D, 20310305D, 20310315D, 20390305D, 20390315D, 20490305D);
        foreach Day in Days do begin
            ALTUniversal.SetRange("Date Field", Day);
            Other.Reset();
            Other.SetFilter("Date Field", ALTUniversal.GetFilter("Date Field"));
            if (Other.GetRangeMin("Date Field") = Day) and (Other.GetRangeMax("Date Field") = Day) then
                Record += 1;
            RecRef.GetTable(ALTUniversal);
            RecRef.Reset();
            RecRef.Field(ALTUniversal.FieldNo("Date Field")).SetFilter(ALTUniversal.GetFilter("Date Field"));
            RecRef.SetTable(Other);
            if Other.GetRangeMin("Date Field") = Day then
                FieldRefs += 1;
            Rows.SetFilter(DateFilter, ALTUniversal.GetFilter("Date Field"));
            if Rows.GetFilter(DateFilter) = ALTUniversal.GetFilter("Date Field") then
                Queries += 1;
            ALTUniversal.SetRange("Date Field", Day, CalcDate('<CM>', Day));
            Other.Reset();
            Other.SetFilter("Date Field", ALTUniversal.GetFilter("Date Field"));
            if (Other.GetRangeMin("Date Field") = Day) and (Other.GetRangeMax("Date Field") = CalcDate('<CM>', Day)) then
                Range += 1;
        end;
        Add(Moment, StrSubstNo('SetFilter %1 of 8, range %2, FieldRef %3, query %4', Record, Range, FieldRefs, Queries));
    end;

    // The filter text of a day as a query and two error texts show it.
    local procedure AddOtherReaders(Moment: Text)
    var
        ALTUniversal: Record "ALT Universal";
        Rows: Query "RPT FilterText Region Rows";
        Days: List of [Date];
        Day: Date;
    begin
        if Moment <> 'after' then
            exit;
        Days.AddRange(20260305D, 20310305D, 20390305D);
        foreach Day in Days do begin
            Rows.SetRange(DateFilter, Day);
            Add(Moment + ' query ' + Format(Date2DMY(Day, 3)), Rows.GetFilter(DateFilter));
            ALTUniversal.SetRange("Date Field", Day);
            if TryFindFirst(ALTUniversal) then;
            Add(Moment + ' find ' + Format(Date2DMY(Day, 3)), GetLastErrorText());
            ALTUniversal.SetFilter("Date Field", '%1|%2', Day, Day + 2);
            if TryGetRangeMin(ALTUniversal) then;
            Add(Moment + ' range ' + Format(Date2DMY(Day, 3)), GetLastErrorText());
        end;
    end;

    // The filter text of a day in a view text given to SetView: how many of the days the record then holds.
    local procedure AddViewText(Moment: Text)
    var
        ALTUniversal: Record "ALT Universal";
        Other: Record "ALT Universal";
        Days: List of [Date];
        Day: Date;
        Same: Integer;
    begin
        Days.AddRange(20260305D, 20310305D, 20310315D, 20390305D);
        foreach Day in Days do begin
            ALTUniversal.SetRange("Date Field", Day);
            Other.SetView('WHERE("Date Field"=FILTER(' + ALTUniversal.GetFilter("Date Field") + '))');
            if Other.GetRangeMin("Date Field") = Day then
                Same += 1;
        end;
        Add(Moment, StrSubstNo('SetView %1 of 4', Same));
    end;

    [TryFunction]
    local procedure TryFindFirst(var ALTUniversal: Record "ALT Universal")
    begin
        ALTUniversal.FindFirst();
    end;

    [TryFunction]
    local procedure TryGetRangeMin(var ALTUniversal: Record "ALT Universal")
    begin
        if ALTUniversal.GetRangeMin("Date Field") = 0D then;
    end;

    // One line: the filter text of each day, whether each is the text of Format, GetFilters and FieldRef.GetFilter of a range.
    local procedure AddFilterTexts(Moment: Text)
    var
        ALTUniversal: Record "ALT Universal";
        RecRef: RecordRef;
        Days: List of [Date];
        Day: Date;
        Line: Text;
        OtherThanFormat: Integer;
    begin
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
                Log.AddCells('row');
            end;
        }
    }

    var
        Log: Codeunit "RPT FilterText Region Log";

    trigger OnPreReport()
    begin
        Log.AddCells('before');
        if Log.GetLanguageId() <> 0 then
            CurrReport.Language := Log.GetLanguageId();
        CurrReport.FormatRegion := Log.GetRegion();
        Log.AddCells('after');
    end;

    trigger OnPostReport()
    begin
        Log.AddCells('post');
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
                Log.AddCells('row');
            end;
        }
    }

    var
        Log: Codeunit "RPT FilterText Region Log";

    trigger OnInitReport()
    begin
        Log.AddCells('init');
    end;

    trigger OnPreReport()
    begin
        Log.AddCells('before');
        if Log.GetRegion() <> '' then begin
            CurrReport.FormatRegion := Log.GetRegion();
            Log.AddCells('after');
        end;
    end;
}

// local object: the property FormatRegion with a region no culture has is under test
report 90305 "RPT FilterText Region Zz"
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
                Log.AddCells('row');
            end;
        }
    }

    var
        Log: Codeunit "RPT FilterText Region Log";

    trigger OnInitReport()
    begin
        Log.AddCells('init');
    end;

    trigger OnPreReport()
    begin
        Log.AddCells('before');
    end;
}

// local object: a query with a filter element on a Date field; no shared query has one
query 90010 "RPT FilterText Region Rows"
{
    elements
    {
        dataitem(Universal; "ALT Universal")
        {
            column(EntryNo; "Entry No.") { }
            filter(DateFilter; "Date Field") { }
        }
    }
}

// local object: the property FormatRegion of a report that gets a SetTableView, with and without its request page, is under test
report 90306 "RPT FilterText Region View"
{
    FormatRegion = 'de-DE';
    ProcessingOnly = true;

    dataset
    {
        dataitem(Universal; "ALT Universal")
        {
            RequestFilterFields = "Date Field";

            trigger OnPreDataItem()
            begin
                Log.Add('item', GetFilter("Date Field"));
            end;

            trigger OnAfterGetRecord()
            begin
                Rows += 1;
            end;
        }
    }

    var
        Log: Codeunit "RPT FilterText Region Log";
        Rows: Integer;

    trigger OnPreReport()
    begin
        Log.Add('before', Universal.GetFilter("Date Field"));
    end;

    trigger OnPostReport()
    begin
        Log.Add('rows', Format(Rows));
    end;
}

// local object: a report without the property that is started by SaveAs, its region set in a trigger or on the report variable
report 90307 "RPT FilterText Region Var"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.AddCells('row');
            end;
        }
    }

    var
        Log: Codeunit "RPT FilterText Region Log";

    trigger OnPreReport()
    begin
        Log.AddCells('before');
        if Log.GetRegion() <> '' then begin
            CurrReport.FormatRegion := Log.GetRegion();
            Log.AddCells('after');
        end;
    end;
}

// local object: the same request page in a report without a region, whose parameters text is under test
report 90308 "RPT FilterText No Region View"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Universal; "ALT Universal")
        {
            RequestFilterFields = "Date Field";
        }
    }
}

// local object: the request page of a report with the property FormatRegion fr-FR, whose date order differs from en-US with the same separator
report 90309 "RPT FilterText Region View Fr"
{
    FormatRegion = 'fr-FR';
    ProcessingOnly = true;

    dataset
    {
        dataitem(Universal; "ALT Universal")
        {
            RequestFilterFields = "Date Field";
        }
    }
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
        Log.UseCells(1);
        Report.Run(Report::"RPT FilterText Region Setter");
        ObserveLines();
        Observer.Expect('before', 'C03/05/39 Format C03/05/39');
        Observer.Expect('after', 'C05.03.39 Format C05.03.39');
        Observer.Expect('row', 'C05.03.39 Format C05.03.39');
        Observer.Expect('post', 'C05.03.39 Format C05.03.39');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetEsESTradnlAfterLanguage1034_ClosingDateFilterText_AsFormat()
    begin
        Initialize();
        RunSetterCells(1034, 'es-ES_tradnl', 1);
        Observer.Expect('before', 'C03/05/39 Format C03/05/39');
        Observer.Expect('after', 'U05/03/39 Format U05/03/39');
        Observer.Expect('row', 'U05/03/39 Format U05/03/39');
        Observer.Expect('post', 'U05/03/39 Format U05/03/39');
        Observer.Verify();
    end;

    local procedure RunSetterCells(LanguageId: Integer; Region: Text; Cells: Option Texts,ClosingDate,ReadBack,OtherReaders,ViewText)
    begin
        Log.Start(LanguageId, Region);
        Log.UseCells(Cells);
        Report.Run(Report::"RPT FilterText Region Setter");
        ObserveLines();
    end;

    local procedure InsertDays(Day: Date)
    var
        ALTUniversal: Record "ALT Universal";
        EntryNo: Integer;
    begin
        for EntryNo := 1 to 3 do begin
            ALTUniversal.Init();
            ALTUniversal."Entry No." := EntryNo;
            ALTUniversal."Date Field" := Day + EntryNo - 1;
            ALTUniversal."Decimal Field" := EntryNo + 0.5;
            ALTUniversal."DateTime Field" := CreateDateTime(ALTUniversal."Date Field", 120000T);
            ALTUniversal.Insert();
        end;
        // A request page does not open in a transaction that has written.
        Commit();
    end;

    local procedure RunView(Day: Date; ShowPage: Boolean)
    var
        ALTUniversal: Record "ALT Universal";
        ViewReport: Report "RPT FilterText Region View";
    begin
        InsertDays(Day);
        Log.Start(0, '');
        ALTUniversal.SetRange("Date Field", Day);
        ViewReport.SetTableView(ALTUniversal);
        ViewReport.UseRequestPage(ShowPage);
        ViewReport.Run();
        ObserveLines();
    end;

    local procedure ParametersOf(Day: Date)
    var
        ALTUniversal: Record "ALT Universal";
        ViewReport: Report "RPT FilterText Region View";
        Parameters: Text;
    begin
        InsertDays(Day);
        ALTUniversal.SetRange("Date Field", Day);
        ViewReport.SetTableView(ALTUniversal);
        Parameters := ViewReport.RunRequestPage();
        ObserveLines();
        Observer.Observe('parameters', Parameters);
    end;

    [Test]
    procedure Report_FormatRegionPropertyDeDE_SetTableView2026_KeepsTheFilter()
    begin
        Initialize();
        RunView(20260305D, false);
        Observer.Expect('before', '05.03.26');
        Observer.Expect('item', '05.03.26');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ViewPageHandler')]
    procedure Report_FormatRegionPropertyDeDE_SetTableView2026_RequestPage()
    begin
        Initialize();
        RunView(20260305D, true);
        Observer.Expect('page', '05.03.26');
        Observer.Expect('before', '05.03.26');
        Observer.Expect('item', '05.03.26');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ViewPageHandler')]
    procedure Report_FormatRegionPropertyDeDE_RunRequestPage2026_Parameters()
    begin
        Initialize();
        ParametersOf(20260305D);
        Observer.Expect('page', '05.03.26');
        Observer.Expect('parameters', '<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT FilterText Region View" id="90306"><DataItems><DataItem name="Universal">VERSION(1) SORTING(Field1) WHERE(Field8=1(2026-03-05))</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionPropertyDeDE_SetTableView2031_KeepsTheFilter()
    begin
        Initialize();
        RunView(20310305D, false);
        Observer.Expect('before', '05.03.31');
        Observer.Expect('item', '05.03.31');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ViewPageHandler')]
    procedure Report_FormatRegionPropertyDeDE_SetTableView2031_RequestPage()
    begin
        Initialize();
        RunView(20310305D, true);
        Observer.Expect('page', '05.03.31');
        Observer.Expect('before', '05.03.31');
        Observer.Expect('item', '05.03.31');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ViewPageHandler')]
    procedure Report_FormatRegionPropertyDeDE_RunRequestPage2031_Parameters()
    begin
        Initialize();
        ParametersOf(20310305D);
        Observer.Expect('page', '05.03.31');
        Observer.Expect('parameters', '<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT FilterText Region View" id="90306"><DataItems><DataItem name="Universal">VERSION(1) SORTING(Field1) WHERE(Field8=1(2031-03-05))</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionPropertyDeDE_SetTableView2039_KeepsTheFilter()
    begin
        Initialize();
        RunView(20390305D, false);
        Observer.Expect('before', '05.03.39');
        Observer.Expect('item', '05.03.39');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ViewPageHandler')]
    procedure Report_FormatRegionPropertyDeDE_SetTableView2039_RequestPage()
    begin
        Initialize();
        RunView(20390305D, true);
        Observer.Expect('page', '05.03.39');
        Observer.Expect('before', '05.03.39');
        Observer.Expect('item', '05.03.39');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ViewPageHandler')]
    procedure Report_FormatRegionPropertyDeDE_RunRequestPage2039_Parameters()
    begin
        Initialize();
        ParametersOf(20390305D);
        Observer.Expect('page', '05.03.39');
        Observer.Expect('parameters', '<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT FilterText Region View" id="90306"><DataItems><DataItem name="Universal">VERSION(1) SORTING(Field1) WHERE(Field8=1(2039-03-05))</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetDeDE_DateFilterText_ReadBackBySetFilter()
    begin
        Initialize();
        RunSetterCells(0, 'de-DE', 2);
        Observer.Expect('before', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('after', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('row', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('post', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetFrFR_DateFilterText_ReadBackBySetFilter()
    begin
        Initialize();
        RunSetterCells(0, 'fr-FR', 2);
        Observer.Expect('before', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('after', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('row', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('post', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetEnGB_DateFilterText_ReadBackBySetFilter()
    begin
        Initialize();
        RunSetterCells(0, 'en-GB', 2);
        Observer.Expect('before', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('after', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('row', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('post', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetEnUS_DateFilterText_ReadBackBySetFilter()
    begin
        Initialize();
        RunSetterCells(0, 'en-US', 2);
        Observer.Expect('before', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('after', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('row', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('post', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetJaJP_DateFilterText_ReadBackBySetFilter()
    begin
        Initialize();
        RunSetterCells(0, 'ja-JP', 2);
        Observer.Expect('before', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('after', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('row', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('post', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetSvSE_DateFilterText_ReadBackBySetFilter()
    begin
        Initialize();
        RunSetterCells(0, 'sv-SE', 2);
        Observer.Expect('before', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('after', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('row', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('post', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetDaDK_DateFilterText_ReadBackBySetFilter()
    begin
        Initialize();
        RunSetterCells(0, 'da-DK', 2);
        Observer.Expect('before', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('after', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('row', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('post', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetNlNL_DateFilterText_ReadBackBySetFilter()
    begin
        Initialize();
        RunSetterCells(0, 'nl-NL', 2);
        Observer.Expect('before', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('after', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('row', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('post', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetDeCH_DateFilterText_ReadBackBySetFilter()
    begin
        Initialize();
        RunSetterCells(0, 'de-CH', 2);
        Observer.Expect('before', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('after', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('row', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('post', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetItIT_DateFilterText_ReadBackBySetFilter()
    begin
        Initialize();
        RunSetterCells(0, 'it-IT', 2);
        Observer.Expect('before', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('after', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('row', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('post', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetEsES_DateFilterText_ReadBackBySetFilter()
    begin
        Initialize();
        RunSetterCells(0, 'es-ES', 2);
        Observer.Expect('before', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('after', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('row', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('post', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetNbNO_DateFilterText_ReadBackBySetFilter()
    begin
        Initialize();
        RunSetterCells(0, 'nb-NO', 2);
        Observer.Expect('before', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('after', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('row', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('post', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetEsESTradnl_DateFilterText_ReadBackBySetFilter()
    begin
        Initialize();
        RunSetterCells(1034, 'es-ES_tradnl', 2);
        Observer.Expect('before', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('after', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('row', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('post', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetDeAT_DateFilterText_ReadBackBySetFilter()
    begin
        Initialize();
        RunSetterCells(3079, 'de-AT', 2);
        Observer.Expect('before', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('after', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('row', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Expect('post', 'SetFilter 8 of 8, range 8, FieldRef 8, query 8');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetDeDE_DateFilterText_OtherReaders()
    begin
        Initialize();
        RunSetterCells(0, 'de-DE', 3);
        Observer.Expect('after query 2026', '05.03.26');
        Observer.Expect('after find 2026', 'There is no ALT Universal within the filter.\\Filters: Date Field: 05.03.26');
        Observer.Expect('after range 2026', 'The filter expression "05.03.26|07.03.26" applied to the field Date Field in the ALT Universal table results in more than one range.');
        Observer.Expect('after query 2031', '05.03.31');
        Observer.Expect('after find 2031', 'There is no ALT Universal within the filter.\\Filters: Date Field: 05.03.31');
        Observer.Expect('after range 2031', 'The filter expression "05.03.31|07.03.31" applied to the field Date Field in the ALT Universal table results in more than one range.');
        Observer.Expect('after query 2039', '05.03.39');
        Observer.Expect('after find 2039', 'There is no ALT Universal within the filter.\\Filters: Date Field: 05.03.39');
        Observer.Expect('after range 2039', 'The filter expression "05.03.39|07.03.39" applied to the field Date Field in the ALT Universal table results in more than one range.');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetDeDE_DateFilterText_ReadBackBySetView()
    begin
        Initialize();
        RunSetterCells(0, 'de-DE', 4);
        Observer.Expect('before', 'SetView 4 of 4');
        Observer.Expect('after', 'SetView 4 of 4');
        Observer.Expect('row', 'SetView 4 of 4');
        Observer.Expect('post', 'SetView 4 of 4');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetSvSE_DateFilterText_OtherReaders()
    begin
        Initialize();
        RunSetterCells(0, 'sv-SE', 3);
        Observer.Expect('after query 2026', '26-03-05');
        Observer.Expect('after find 2026', 'There is no ALT Universal within the filter.\\Filters: Date Field: 26-03-05');
        Observer.Expect('after range 2026', 'The filter expression "26-03-05|26-03-07" applied to the field Date Field in the ALT Universal table results in more than one range.');
        Observer.Expect('after query 2031', '31-03-05');
        Observer.Expect('after find 2031', 'There is no ALT Universal within the filter.\\Filters: Date Field: 31-03-05');
        Observer.Expect('after range 2031', 'The filter expression "31-03-05|31-03-07" applied to the field Date Field in the ALT Universal table results in more than one range.');
        Observer.Expect('after query 2039', '39-03-05');
        Observer.Expect('after find 2039', 'There is no ALT Universal within the filter.\\Filters: Date Field: 39-03-05');
        Observer.Expect('after range 2039', 'The filter expression "39-03-05|39-03-07" applied to the field Date Field in the ALT Universal table results in more than one range.');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetSvSE_DateFilterText_ReadBackBySetView()
    begin
        Initialize();
        RunSetterCells(0, 'sv-SE', 4);
        Observer.Expect('before', 'SetView 4 of 4');
        Observer.Expect('after', 'SetView 4 of 4');
        Observer.Expect('row', 'SetView 4 of 4');
        Observer.Expect('post', 'SetView 4 of 4');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionSetDeDEInSaveAs_DateFilterText_AsFormat()
    begin
        Initialize();
        SaveProperty(Report::"RPT FilterText Region Var", 'de-DE');
        Observer.Expect('before', '03/05/26 03/05/31 03/05/38 03/05/39 03/05/45 03/05/49 as Format | Date Field: 03/05/39..03/05/49 | 03/05/39..03/05/49');
        Observer.Expect('after', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Expect('row', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionOfReportVariableDeDE_DateFilterText_AsFormat()
    var
        VarReport: Report "RPT FilterText Region Var";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        Initialize();
        TempBlob.CreateOutStream(OutStr);
        VarReport.FormatRegion := 'de-DE';
        VarReport.SaveAs('', ReportFormat::Xml, OutStr);
        ObserveLines();
        Observer.Expect('before', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Expect('row', '05.03.26 05.03.31 05.03.38 05.03.39 05.03.45 05.03.49 as Format | Date Field: 05.03.39..05.03.49 | 05.03.39..05.03.49');
        Observer.Verify();
    end;

    [Test]
    procedure Report_FormatRegionPropertyDeDE_SetTableViewDecimalAndDateTime_KeepsTheFilter()
    var
        ALTUniversal: Record "ALT Universal";
        ViewReport: Report "RPT FilterText Region View";
    begin
        Initialize();
        InsertDays(20260305D);
        ViewReport.UseRequestPage(false);
        ALTUniversal.SetRange("Decimal Field", 2.5);
        ViewReport.SetTableView(ALTUniversal);
        ViewReport.Run();
        ObserveLines();
        Observer.Expect('before', '');
        Observer.Expect('item', '');
        Observer.Expect('rows', '1');
        Clear(ViewReport);
        ViewReport.UseRequestPage(false);
        Log.Start(0, '');
        ALTUniversal.Reset();
        ALTUniversal.SetRange("DateTime Field", CreateDateTime(20260305D, 120000T), CreateDateTime(20260306D, 120000T));
        ViewReport.SetTableView(ALTUniversal);
        ViewReport.Run();
        ObserveLines();
        Observer.Expect('before', '');
        Observer.Expect('item', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NoRegionViewPageHandler')]
    procedure Report_NoFormatRegion_RunRequestPage_Parameters()
    var
        ALTUniversal: Record "ALT Universal";
        ViewReport: Report "RPT FilterText No Region View";
        Days: List of [Date];
        Day: Date;
    begin
        Initialize();
        Commit();
        Days.AddRange(20260305D, 20310305D, 20390305D);
        foreach Day in Days do begin
            Clear(ViewReport);
            ALTUniversal.SetRange("Date Field", Day, 20490305D);
            ViewReport.SetTableView(ALTUniversal);
            Log.Add('parameters', ViewReport.RunRequestPage());
        end;
        ObserveLines();
        Observer.Expect('page', '03/05/26..03/05/49');
        Observer.Expect('parameters', '<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT FilterText No Region View" id="90308"><DataItems><DataItem name="Universal">VERSION(1) SORTING(Field1) WHERE(Field8=1(2026-03-05..2049-03-05))</DataItem></DataItems></ReportParameters>');
        Observer.Expect('page', '03/05/31..03/05/49');
        Observer.Expect('parameters', '<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT FilterText No Region View" id="90308"><DataItems><DataItem name="Universal">VERSION(1) SORTING(Field1) WHERE(Field8=1(2031-03-05..2049-03-05))</DataItem></DataItems></ReportParameters>');
        Observer.Expect('page', '03/05/39..03/05/49');
        Observer.Expect('parameters', '<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT FilterText No Region View" id="90308"><DataItems><DataItem name="Universal">VERSION(1) SORTING(Field1) WHERE(Field8=1(2039-03-05..2049-03-05))</DataItem></DataItems></ReportParameters>');
        Observer.Verify();
    end;

    // The parameters text after the handler gave the text of the page's filter to SetFilter, once per day.
    local procedure ObserveGivenBack(ReportId: Integer)
    var
        ALTUniversal: Record "ALT Universal";
        ViewDe: Report "RPT FilterText Region View";
        ViewFr: Report "RPT FilterText Region View Fr";
        Days: List of [Date];
        Day: Date;
        Parameters: Text;
    begin
        Commit();
        Days.AddRange(20260305D, 20310305D, 20310315D, 20390305D);
        foreach Day in Days do begin
            Clear(ViewDe);
            Clear(ViewFr);
            ALTUniversal.SetRange("Date Field", Day);
            ViewDe.SetTableView(ALTUniversal);
            ViewFr.SetTableView(ALTUniversal);
            if ReportId = Report::"RPT FilterText Region View" then
                Parameters := ViewDe.RunRequestPage()
            else
                Parameters := ViewFr.RunRequestPage();
            Log.Add('day', CopyStr(Parameters, StrPos(Parameters, 'WHERE'), 28));
        end;
        ObserveLines();
    end;

    [Test]
    [HandlerFunctions('GiveBackDeHandler')]
    procedure Report_FormatRegionPropertyDeDE_RequestPageFilterTextGivenBack_SameDay()
    begin
        Initialize();
        ObserveGivenBack(Report::"RPT FilterText Region View");
        Observer.Expect('page', '05.03.26');
        Observer.Expect('day', 'WHERE(Field8=1(2026-03-05))<');
        Observer.Expect('page', '05.03.31');
        Observer.Expect('day', 'WHERE(Field8=1(2031-03-05))<');
        Observer.Expect('page', '15.03.31');
        Observer.Expect('day', 'WHERE(Field8=1(2031-03-15))<');
        Observer.Expect('page', '05.03.39');
        Observer.Expect('day', 'WHERE(Field8=1(2039-03-05))<');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('GiveBackFrHandler')]
    procedure Report_FormatRegionPropertyFrFR_RequestPageFilterTextGivenBack_SameDay()
    begin
        Initialize();
        ObserveGivenBack(Report::"RPT FilterText Region View Fr");
        Observer.Expect('page', '05/03/26');
        Observer.Expect('day', 'WHERE(Field8=1(2026-03-05))<');
        Observer.Expect('page', '05/03/31');
        Observer.Expect('day', 'WHERE(Field8=1(2031-03-05))<');
        Observer.Expect('page', '15/03/31');
        Observer.Expect('day', 'WHERE(Field8=1(2031-03-15))<');
        Observer.Expect('page', '05/03/39');
        Observer.Expect('day', 'WHERE(Field8=1(2039-03-05))<');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure NoRegionViewPageHandler(var ViewPage: TestRequestPage "RPT FilterText No Region View")
    begin
        Log.Add('page', ViewPage.Universal.GetFilter("Date Field"));
        ViewPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure ViewPageHandler(var ViewPage: TestRequestPage "RPT FilterText Region View")
    begin
        Log.Add('page', ViewPage.Universal.GetFilter("Date Field"));
        ViewPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure GiveBackDeHandler(var ViewPage: TestRequestPage "RPT FilterText Region View")
    begin
        Log.Add('page', ViewPage.Universal.GetFilter("Date Field"));
        ViewPage.Universal.SetFilter("Date Field", ViewPage.Universal.GetFilter("Date Field"));
        ViewPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure GiveBackFrHandler(var ViewPage: TestRequestPage "RPT FilterText Region View Fr")
    begin
        Log.Add('page', ViewPage.Universal.GetFilter("Date Field"));
        ViewPage.Universal.SetFilter("Date Field", ViewPage.Universal.GetFilter("Date Field"));
        ViewPage.OK().Invoke();
    end;
}
