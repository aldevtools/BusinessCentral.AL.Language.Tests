// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getrangemin-method
// Scope: in-scope. GetRangeMin and GetRangeMax of a Date field filtered by text in short forms (4, 6 and 8 digits, with separators).
// Fixtures used: Probe Observer (69160) from the AL Language Coverage Tests app; self-contained objects 67358 (table) and 67359 (tests)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: SetFilter(Field, '0201'), '02012026', '02-01-26', '2026-02-01' and, in a German session (language 1031), '020126'; the answers of GetRangeMin and GetRangeMax (as XML dates, Format(Date, 0, 9)).
//   Forms without a year take it from a date: WorkDate is set to a fixed date, the test is run with two different WorkDates, so the answers do not depend on the day the test runs.
//   Corpus issue 576 item 4.
// Area of the tests from GetFilter_SetRangeOfOneDay_YearsAround2049 on: the year in the text of a filter on a Date or DateTime (al-runner issue 11506),
//   measured on a local BC 28.5.54976.60484. The year has two digits from 1950 to 2049 and four before and after, however the filter
//   was set and read (GetView writes yyyy-mm-dd), and where a cell sets the text again, it gives the same days (a closing date shows a C). They also use ALT Universal, ALT List Page
//   and the query "LT Y62 DFQ NotZero".
// BC versions: 27, 28, 29

table 67358 "LT DTF Table"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Day; Date) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 67359 "LT DTF Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryRange(FilterText: Text; var Result: Text)
    var
        Rec: Record "LT DTF Table";
    begin
        Rec.SetFilter(Day, FilterText);
        Result := Format(Rec.GetRangeMin(Day), 0, 9) + ' .. ' + Format(Rec.GetRangeMax(Day), 0, 9) + ' | filter ' + Rec.GetFilter(Day);
    end;

    local procedure Run(Name: Text; FilterText: Text; var Observer: Codeunit "Probe Observer")
    var
        Result: Text;
    begin
        ClearLastError();
        Result := '';
        if TryRange(FilterText, Result) then
            Observer.Observe(Name, 'ok:' + Result)
        else begin
            Observer.Observe(Name, 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
            ClearLastError();
        end;
    end;

    [Test]
    procedure GetRange_DateTextForms_English()
    var
        Observer: Codeunit "Probe Observer";
        SavedLanguage: Integer;
        SavedWorkDate: Date;
    begin
        SavedLanguage := GlobalLanguage();
        SavedWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(DMY2Date(15, 6, 2031));
        Run('four_digits', '0201', Observer);
        Run('eight_digits', '02012026', Observer);
        Run('separators_short_year', '02-01-26', Observer);
        Run('separators_iso', '2026-02-01', Observer);
        Run('separators_slash_short_year', '02/01/26', Observer);
        WorkDate(SavedWorkDate);
        GlobalLanguage(SavedLanguage);
        Observer.Expect('four_digits', 'ok:2031-02-01 .. 2031-02-01 | filter 02/01/31');
        Observer.Expect('eight_digits', 'ok:2026-02-01 .. 2026-02-01 | filter 02/01/26');
        Observer.Expect('separators_short_year', 'ok:2026-02-01 .. 2026-02-01 | filter 02/01/26');
        Observer.Expect('separators_iso', 'ok:2026-02-01 .. 2026-02-01 | filter 02/01/26');
        Observer.Expect('separators_slash_short_year', 'ok:2026-02-01 .. 2026-02-01 | filter 02/01/26');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_FourDigits_OtherWorkDate()
    var
        Observer: Codeunit "Probe Observer";
        SavedLanguage: Integer;
        SavedWorkDate: Date;
    begin
        SavedLanguage := GlobalLanguage();
        SavedWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(DMY2Date(15, 6, 2038));
        Run('four_digits', '0201', Observer);
        WorkDate(SavedWorkDate);
        GlobalLanguage(SavedLanguage);
        Observer.Expect('four_digits', 'ok:2038-02-01 .. 2038-02-01 | filter 02/01/38');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_SixDigits_German()
    var
        Observer: Codeunit "Probe Observer";
        SavedLanguage: Integer;
        SavedWorkDate: Date;
    begin
        SavedLanguage := GlobalLanguage();
        SavedWorkDate := WorkDate();
        GlobalLanguage(1031);
        WorkDate(DMY2Date(15, 6, 2031));
        Run('six_digits', '020126', Observer);
        Run('eight_digits', '02012026', Observer);
        Run('four_digits', '0201', Observer);
        Run('separators_short_year', '02.01.26', Observer);
        WorkDate(SavedWorkDate);
        GlobalLanguage(SavedLanguage);
        Observer.Expect('six_digits', 'ok:2026-02-01 .. 2026-02-01 | filter 02/01/26');
        Observer.Expect('eight_digits', 'ok:2026-02-01 .. 2026-02-01 | filter 02/01/26');
        Observer.Expect('four_digits', 'ok:2031-02-01 .. 2031-02-01 | filter 02/01/31');
        Observer.Expect('separators_short_year', 'ok:2026-02-01 .. 2026-02-01 | filter 02/01/26');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_SixDigits_English()
    var
        Observer: Codeunit "Probe Observer";
        SavedLanguage: Integer;
        SavedWorkDate: Date;
    begin
        SavedLanguage := GlobalLanguage();
        SavedWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(DMY2Date(15, 6, 2031));
        Run('six_digits', '020126', Observer);
        WorkDate(SavedWorkDate);
        GlobalLanguage(SavedLanguage);
        Observer.Expect('six_digits', 'ok:2026-02-01 .. 2026-02-01 | filter 02/01/26');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_DayAboveTwelve_English()
    var
        Observer: Codeunit "Probe Observer";
        SavedLanguage: Integer;
        SavedWorkDate: Date;
    begin
        SavedLanguage := GlobalLanguage();
        SavedWorkDate := WorkDate();
        GlobalLanguage(1033);
        WorkDate(DMY2Date(15, 6, 2031));
        Run('dd_mm_four', '1301', Observer);
        Run('mm_dd_four', '0113', Observer);
        Run('dd_mm_yy_six', '130126', Observer);
        Run('mm_dd_yy_six', '011326', Observer);
        Run('dd_mm_yyyy_eight', '13012026', Observer);
        Run('mm_dd_yyyy_eight', '01132026', Observer);
        Run('dd_mm_yy_separators', '13-01-26', Observer);
        Run('mm_dd_yy_separators', '01-13-26', Observer);
        WorkDate(SavedWorkDate);
        GlobalLanguage(SavedLanguage);
        Observer.Expect('dd_mm_four', 'error:The filter "1301" is not valid for the Day field on the LT DTF Table table. The format of the Date ''1301'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Filter:CSide');
        Observer.Expect('mm_dd_four', 'ok:2031-01-13 .. 2031-01-13 | filter 01/13/31');
        Observer.Expect('dd_mm_yy_six', 'error:The filter "130126" is not valid for the Day field on the LT DTF Table table. The format of the Date ''130126'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Filter:CSide');
        Observer.Expect('mm_dd_yy_six', 'ok:2026-01-13 .. 2026-01-13 | filter 01/13/26');
        Observer.Expect('dd_mm_yyyy_eight', 'error:The filter "13012026" is not valid for the Day field on the LT DTF Table table. The format of the Date ''13012026'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Filter:CSide');
        Observer.Expect('mm_dd_yyyy_eight', 'ok:2026-01-13 .. 2026-01-13 | filter 01/13/26');
        Observer.Expect('dd_mm_yy_separators', 'error:The filter "13-01-26" is not valid for the Day field on the LT DTF Table table. The format of the Date ''13-01-26'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Filter:CSide');
        Observer.Expect('mm_dd_yy_separators', 'ok:2026-01-13 .. 2026-01-13 | filter 01/13/26');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_DayAboveTwelve_German_ShortForms()
    var
        Observer: Codeunit "Probe Observer";
        SavedLanguage: Integer;
        SavedWorkDate: Date;
    begin
        SavedLanguage := GlobalLanguage();
        SavedWorkDate := WorkDate();
        GlobalLanguage(1031);
        WorkDate(DMY2Date(15, 6, 2031));
        Run('dd_mm_four', '1301', Observer);
        Run('mm_dd_four', '0113', Observer);
        Run('dd_mm_yy_six', '130126', Observer);
        Run('mm_dd_yy_six', '011326', Observer);
        WorkDate(SavedWorkDate);
        GlobalLanguage(SavedLanguage);
        Observer.Expect('dd_mm_four', 'error:Der Filter ''1301'' ist für das Feld ''Day'' der Tabelle ''LT DTF Table'' nicht gültig. Das Format Date „1301“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden.|Filter:CSide');
        Observer.Expect('mm_dd_four', 'ok:2031-01-13 .. 2031-01-13 | filter 01/13/31');
        Observer.Expect('dd_mm_yy_six', 'error:Der Filter ''130126'' ist für das Feld ''Day'' der Tabelle ''LT DTF Table'' nicht gültig. Das Format Date „130126“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden.|Filter:CSide');
        Observer.Expect('mm_dd_yy_six', 'ok:2026-01-13 .. 2026-01-13 | filter 01/13/26');
        Observer.Verify();
    end;

    [Test]
    procedure GetRange_DayAboveTwelve_German_EightDigits()
    var
        Observer: Codeunit "Probe Observer";
        SavedLanguage: Integer;
        SavedWorkDate: Date;
    begin
        SavedLanguage := GlobalLanguage();
        SavedWorkDate := WorkDate();
        GlobalLanguage(1031);
        WorkDate(DMY2Date(15, 6, 2031));
        Run('dd_mm_yyyy_eight', '13012026', Observer);
        Run('mm_dd_yyyy_eight', '01132026', Observer);
        WorkDate(SavedWorkDate);
        GlobalLanguage(SavedLanguage);
        Observer.Expect('dd_mm_yyyy_eight', 'error:Der Filter ''13012026'' ist für das Feld ''Day'' der Tabelle ''LT DTF Table'' nicht gültig. Das Format Date „13012026“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden.|Filter:CSide');
        Observer.Expect('mm_dd_yyyy_eight', 'ok:2026-01-13 .. 2026-01-13 | filter 01/13/26');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        ALTFixtureCleanup: Codeunit ALTFixtureCleanup;
    begin
        ALTFixtureCleanup.Initialize();
    end;

    // The filter text, and the days that SetFilter reads from that text again.
    local procedure TextAndReadBack(var Rec: Record "LT DTF Table"): Text
    var
        Again: Record "LT DTF Table";
        FilterText: Text;
    begin
        FilterText := Rec.GetFilter(Day);
        Again.SetFilter(Day, FilterText);
        exit(FilterText + ' | ' + DayText(Again.GetRangeMin(Day)) + ' .. ' + DayText(Again.GetRangeMax(Day)));
    end;

    // Format 9 writes a closing date as the normal date of that day.
    local procedure DayText(Day: Date): Text
    begin
        if Day = ClosingDate(Day) then
            exit('C' + Format(Day, 0, 9));
        exit(Format(Day, 0, 9));
    end;

    local procedure TextOfDay(Day: Date): Text
    var
        Rec: Record "LT DTF Table";
    begin
        Rec.SetRange(Day, Day);
        exit(TextAndReadBack(Rec));
    end;

    [Test]
    procedure GetFilter_SetRangeOfOneDay_YearsAround2049()
    var
        Observer: Codeunit "Probe Observer";
        Years: List of [Integer];
        Y: Integer;
    begin
        Initialize();
        Years.AddRange(1929, 1930, 1939, 1949, 1950, 2030, 2031, 2038, 2039, 2040, 2041, 2042, 2043, 2044, 2045, 2046, 2047, 2048, 2049, 2050, 2051, 2099);
        foreach Y in Years do
            Observer.Observe('y' + Format(Y, 0, 9), TextOfDay(DMY2Date(2, 1, Y)));
        Observer.Expect('y1929', '01/02/1929 | 1929-01-02 .. 1929-01-02');
        Observer.Expect('y1930', '01/02/1930 | 1930-01-02 .. 1930-01-02');
        Observer.Expect('y1939', '01/02/1939 | 1939-01-02 .. 1939-01-02');
        Observer.Expect('y1949', '01/02/1949 | 1949-01-02 .. 1949-01-02');
        Observer.Expect('y1950', '01/02/50 | 1950-01-02 .. 1950-01-02');
        Observer.Expect('y2030', '01/02/30 | 2030-01-02 .. 2030-01-02');
        Observer.Expect('y2031', '01/02/31 | 2031-01-02 .. 2031-01-02');
        Observer.Expect('y2038', '01/02/38 | 2038-01-02 .. 2038-01-02');
        Observer.Expect('y2039', '01/02/39 | 2039-01-02 .. 2039-01-02');
        Observer.Expect('y2040', '01/02/40 | 2040-01-02 .. 2040-01-02');
        Observer.Expect('y2041', '01/02/41 | 2041-01-02 .. 2041-01-02');
        Observer.Expect('y2042', '01/02/42 | 2042-01-02 .. 2042-01-02');
        Observer.Expect('y2043', '01/02/43 | 2043-01-02 .. 2043-01-02');
        Observer.Expect('y2044', '01/02/44 | 2044-01-02 .. 2044-01-02');
        Observer.Expect('y2045', '01/02/45 | 2045-01-02 .. 2045-01-02');
        Observer.Expect('y2046', '01/02/46 | 2046-01-02 .. 2046-01-02');
        Observer.Expect('y2047', '01/02/47 | 2047-01-02 .. 2047-01-02');
        Observer.Expect('y2048', '01/02/48 | 2048-01-02 .. 2048-01-02');
        Observer.Expect('y2049', '01/02/49 | 2049-01-02 .. 2049-01-02');
        Observer.Expect('y2050', '01/02/2050 | 2050-01-02 .. 2050-01-02');
        Observer.Expect('y2051', '01/02/2051 | 2051-01-02 .. 2051-01-02');
        Observer.Expect('y2099', '01/02/2099 | 2099-01-02 .. 2099-01-02');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilter_FourDigitYearText_YearsAround2049()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('y2039', '01/02/2039', Observer);
        Run('y2040', '01/02/2040', Observer);
        Run('y2049', '12/31/2049', Observer);
        Run('y2050', '01/01/2050', Observer);
        Run('iso2044', '2044-02-29', Observer);
        Run('range', '2039-01-02..2049-12-31', Observer);
        Run('across2049', '12/31/2049..01/01/2050', Observer);
        Run('y1949', '01/02/1949', Observer);
        Observer.Expect('y2039', 'ok:2039-01-02 .. 2039-01-02 | filter 01/02/39');
        Observer.Expect('y2040', 'ok:2040-01-02 .. 2040-01-02 | filter 01/02/40');
        Observer.Expect('y2049', 'ok:2049-12-31 .. 2049-12-31 | filter 12/31/49');
        Observer.Expect('y2050', 'ok:2050-01-01 .. 2050-01-01 | filter 01/01/2050');
        Observer.Expect('iso2044', 'ok:2044-02-29 .. 2044-02-29 | filter 02/29/44');
        Observer.Expect('range', 'ok:2039-01-02 .. 2049-12-31 | filter 01/02/39..12/31/49');
        Observer.Expect('across2049', 'ok:2049-12-31 .. 2050-01-01 | filter 12/31/49..01/01/2050');
        Observer.Expect('y1949', 'ok:1949-01-02 .. 1949-01-02 | filter 01/02/1949');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilter_TextWithoutYear_WorkDateAfter2038()
    var
        Observer: Codeunit "Probe Observer";
        SavedWorkDate: Date;
    begin
        Initialize();
        SavedWorkDate := WorkDate();
        WorkDate(DMY2Date(15, 6, 2039));
        Run('w2039', '0201', Observer);
        WorkDate(DMY2Date(15, 6, 2041));
        Run('w2041', '02/01', Observer);
        Run('w2041_range', '0201..0301', Observer);
        WorkDate(DMY2Date(15, 6, 2049));
        Run('w2049', '0201', Observer);
        WorkDate(DMY2Date(15, 6, 2050));
        Run('w2050', '0201', Observer);
        WorkDate(SavedWorkDate);
        Observer.Expect('w2039', 'ok:2039-02-01 .. 2039-02-01 | filter 02/01/39');
        Observer.Expect('w2041', 'ok:2041-02-01 .. 2041-02-01 | filter 02/01/41');
        Observer.Expect('w2041_range', 'ok:2041-02-01 .. 2041-03-01 | filter 02/01/41..03/01/41');
        Observer.Expect('w2049', 'ok:2049-02-01 .. 2049-02-01 | filter 02/01/49');
        Observer.Expect('w2050', 'ok:2050-02-01 .. 2050-02-01 | filter 02/01/2050');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilter_Expressions_YearsAfter2038()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DTF Table";
    begin
        Initialize();
        Rec.SetRange(Day, 20390102D, 20491231D);
        Observer.Observe('setrange', TextAndReadBack(Rec));
        Rec.SetFilter(Day, '%1', 20400102D);
        Observer.Observe('placeholder', TextAndReadBack(Rec));
        Rec.SetFilter(Day, '%1..%2', 20390102D, 20500101D);
        Observer.Observe('placeholder_range', TextAndReadBack(Rec));
        Rec.SetFilter(Day, '%1..', 20400102D);
        Observer.Observe('open_end', Rec.GetFilter(Day));
        Rec.SetFilter(Day, '..%1', 20400102D);
        Observer.Observe('open_start', Rec.GetFilter(Day));
        Rec.SetFilter(Day, '>=%1&<%2', 20400102D, 20490102D);
        Observer.Observe('and', Rec.GetFilter(Day));
        Rec.SetFilter(Day, '%1|<>%2', 20400102D, 20490102D);
        Observer.Observe('or_not_equal', Rec.GetFilter(Day));
        Rec.SetFilter(Day, '>%1|<=%2|=%3', 20400102D, 20390102D, 20391231D);
        Observer.Observe('or_operators', Rec.GetFilter(Day));
        Rec.SetFilter(Day, '%1|%2', 0D, 20490102D);
        Observer.Observe('or_blank', Rec.GetFilter(Day));
        Observer.Expect('setrange', '01/02/39..12/31/49 | 2039-01-02 .. 2049-12-31');
        Observer.Expect('placeholder', '01/02/40 | 2040-01-02 .. 2040-01-02');
        Observer.Expect('placeholder_range', '01/02/39..01/01/2050 | 2039-01-02 .. 2050-01-01');
        Observer.Expect('open_end', '01/02/40..');
        Observer.Expect('open_start', '..01/02/40');
        Observer.Expect('and', '>=01/02/40&<01/02/49');
        Observer.Expect('or_not_equal', '01/02/40|<>01/02/49');
        Observer.Expect('or_operators', '>01/02/40|<=01/02/39|12/31/39');
        Observer.Expect('or_blank', '''''|01/02/49');
        Observer.Verify();
    end;

    [Test]
    procedure FilterReaders_DateIn2039To2049()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DTF Table";
        Other: Record "LT DTF Table";
        RecRef: RecordRef;
    begin
        Initialize();
        Rec.SetRange(Day, 20390102D, 20491231D);
        Observer.Observe('getfilters', Rec.GetFilters());
        Observer.Observe('getview', Rec.GetView(false));
        RecRef.GetTable(Rec);
        Observer.Observe('fieldref', RecRef.Field(Rec.FieldNo(Day)).GetFilter());
        Observer.Observe('recref_getfilters', RecRef.GetFilters());
        Other.SetView(Rec.GetView(false));
        Observer.Observe('setview', Other.GetFilter(Day));
        Other.Reset();
        Rec.CopyFilter(Day, Other.Day);
        Observer.Observe('copyfilter', Other.GetFilter(Day));
        Other.Reset();
        Other.FilterGroup(2);
        Other.SetRange(Day, 20400102D);
        Observer.Observe('group2', Other.GetFilter(Day));
        Observer.Expect('getfilters', 'Day: 01/02/39..12/31/49');
        Observer.Expect('getview', 'VERSION(1) SORTING(Field1) WHERE(Field2=1(2039-01-02..2049-12-31))');
        Observer.Expect('fieldref', '01/02/39..12/31/49');
        Observer.Expect('recref_getfilters', 'Day: 01/02/39..12/31/49');
        Observer.Expect('setview', '01/02/39..12/31/49');
        Observer.Expect('copyfilter', '01/02/39..12/31/49');
        Observer.Expect('group2', '01/02/40');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilter_ClosingDate_YearsAround2049()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DTF Table";
    begin
        Initialize();
        Observer.Observe('c2030', TextOfDay(ClosingDate(20301231D)));
        Observer.Observe('c2031', TextOfDay(ClosingDate(20311231D)));
        Observer.Observe('c2039', TextOfDay(ClosingDate(20391231D)));
        Observer.Observe('c2049', TextOfDay(ClosingDate(20491231D)));
        Observer.Observe('c2050', TextOfDay(ClosingDate(20501231D)));
        Rec.SetRange(Day, 20391231D, ClosingDate(20391231D));
        Observer.Observe('to_closing', TextAndReadBack(Rec));
        Observer.Expect('c2030', 'C12/31/30 | C2030-12-31 .. C2030-12-31');
        Observer.Expect('c2031', 'C12/31/31 | C2031-12-31 .. C2031-12-31');
        Observer.Expect('c2039', 'C12/31/39 | C2039-12-31 .. C2039-12-31');
        Observer.Expect('c2049', 'C12/31/49 | C2049-12-31 .. C2049-12-31');
        Observer.Expect('c2050', 'C12/31/2050 | C2050-12-31 .. C2050-12-31');
        Observer.Expect('to_closing', '12/31/39..C12/31/39 | 2039-12-31 .. C2039-12-31');
        Observer.Verify();
    end;

    [Test]
    procedure GetFilter_DateTime_YearsAround2049()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "ALT Universal";
        Y: Integer;
    begin
        Initialize();
        foreach Y in YearList() do begin
            Rec.SetRange("DateTime Field", CreateDateTime(DMY2Date(2, 1, Y), 120000T));
            Observer.Observe('y' + Format(Y, 0, 9), Rec.GetFilter("DateTime Field"));
        end;
        Rec.SetFilter("DateTime Field", '01/02/39');
        Observer.Observe('text', Rec.GetFilter("DateTime Field"));
        Observer.Expect('y1949', '01/02/1949 12:00 PM');
        Observer.Expect('y1950', '01/02/50 12:00 PM');
        Observer.Expect('y2030', '01/02/30 12:00 PM');
        Observer.Expect('y2031', '01/02/31 12:00 PM');
        Observer.Expect('y2038', '01/02/38 12:00 PM');
        Observer.Expect('y2039', '01/02/39 12:00 PM');
        Observer.Expect('y2040', '01/02/40 12:00 PM');
        Observer.Expect('y2049', '01/02/49 12:00 PM');
        Observer.Expect('y2050', '01/02/2050 12:00 PM');
        Observer.Expect('text', '01/02/39 12:00 AM..01/02/39 11:59:59 PM');
        Observer.Verify();
    end;

    local procedure YearList() Years: List of [Integer]
    begin
        Years.AddRange(1949, 1950, 2030, 2031, 2038, 2039, 2040, 2049, 2050);
    end;

    [Test]
    procedure GetFilter_German_YearsAfter2038()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT DTF Table";
        SavedLanguage: Integer;
    begin
        Initialize();
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1031);
        Run('y38', '02.01.38', Observer);
        Run('y39', '02.01.39', Observer);
        Run('y2050', '01.01.2050', Observer);
        Rec.SetRange(Day, 20390102D, 20491231D);
        Observer.Observe('setrange', Rec.GetFilter(Day));
        Observer.Observe('getfilters', Rec.GetFilters());
        GlobalLanguage(SavedLanguage);
        Observer.Expect('y38', 'ok:2038-02-01 .. 2038-02-01 | filter 02/01/38');
        Observer.Expect('y39', 'ok:2039-02-01 .. 2039-02-01 | filter 02/01/39');
        Observer.Expect('y2050', 'ok:2050-01-01 .. 2050-01-01 | filter 01/01/2050');
        Observer.Expect('setrange', '01/02/39..12/31/49');
        Observer.Expect('getfilters', 'Day: 01/02/39..12/31/49');
        Observer.Verify();
    end;

    [Test]
    procedure TestPageFilter_DateIn2039To2049()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "ALT Universal";
        ListPage: TestPage "ALT List Page";
    begin
        Initialize();
        ListPage.OpenView();
        ListPage.Filter.SetFilter("Date Field", '01/02/39..12/31/49');
        Observer.Observe('testpage', ListPage.Filter.GetFilter("Date Field"));
        ListPage.Filter.SetFilter("Date Field", '2039-01-02..2049-12-31');
        Observer.Observe('testpage_iso', ListPage.Filter.GetFilter("Date Field"));
        ListPage.Close();
        Rec.SetRange("Date Field", 20400102D);
        ListPage.Trap();
        Page.Run(Page::"ALT List Page", Rec);
        Observer.Observe('page_run', ListPage.Filter.GetFilter("Date Field"));
        ListPage.Close();
        Observer.Expect('testpage', '01/02/39..12/31/49');
        Observer.Expect('testpage_iso', '01/02/39..12/31/49');
        Observer.Expect('page_run', '01/02/40');
        Observer.Verify();
    end;

    [Test]
    procedure QueryFilter_DateIn2039To2049()
    var
        Observer: Codeunit "Probe Observer";
        Rows: Query "LT Y62 DFQ NotZero";
    begin
        Initialize();
        Rows.SetRange(D, 20390102D, 20491231D);
        Observer.Observe('setrange', Rows.GetFilter(D));
        Rows.SetFilter(D, '01/02/39|>=%1', 20500101D);
        Observer.Observe('setfilter', Rows.GetFilter(D));
        Observer.Expect('setrange', '01/02/39..12/31/49');
        Observer.Expect('setfilter', '01/02/39|>=01/01/2050');
        Observer.Verify();
    end;

    [Test]
    procedure QueryGetFilters_DateIn2039To2049()
    var
        Observer: Codeunit "Probe Observer";
        Rows: Query "LT Y62 DFQ NotZero";
    begin
        Initialize();
        Rows.SetRange(D, 20390102D, 20491231D);
        Observer.Observe('getfilters', Rows.GetFilters());
        Observer.Expect('getfilters', 'D: 01/02/39..12/31/49, Amount: >0');
        Observer.Verify();
    end;
}
