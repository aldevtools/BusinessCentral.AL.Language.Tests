// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-formatregion-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-joker-integer-integer-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALTFixtureCleanup, ALT Universal (60000)
// Area (al-runner issue 8094): the text of a Date, a DateTime and a Time inside a report that has a format region. BDRegionTests.Codeunit.al
//   holds two days of 2024 and 2025 with the format numbers 0 and 4; this file holds the years and the other format numbers.
//   Region: CurrReport.FormatRegion := in OnPreReport for 17 regions, five of them after their CurrReport.Language; the FormatRegion property de-DE
//   and zz-ZZ; a report without a region as the control.
//   Years: 5, 999, 1000, 1753, 1899, 1900, 1949, 1950, 1999, 2000, 2049, 2050, 2100, 9999.
//   Readers: Format with the format numbers 0 to 9 and with a length, StrSubstNo, GetFilter, a dataset column of SaveAs Xml.
//   Filters of a Date, a DateTime and a Time: GetFilter, GetFilters, GetView, and what SetFilter reads from the GetFilter text. Evaluate of every text
//   that Format writes for a Date. Milliseconds with one to three digits. Code of a codeunit and of another report variable that the report calls. An
//   XmlPort that the report runs, FormatEvaluate Legacy and Xml. Region and language: also de-AT and es-ES_tradnl without a language, 1033 and 1043 with nl-BE, 1031 with
//   de-DE and fr-FR, 1036 with fr-FR, 1030 with da-DK. The FormatRegion property en-GB.
// Results: in every region Format writes two digits of the year from 1950 to 2049 and four outside (5, 999 and 1000 too), in the region's order and with its
//   separator; a dataset column always writes four. The format numbers 1, 2, 3, 5 and 6 of a Date follow the same year rule: 1 is as 0, 2 and 5 are the digits in
//   the region's order (2 with a D), 3 is year, month and day with the region's separator, 6 the same without one. 4 and 7 write the month in the report's language. 8 is
//   InvalidStandardFormat, 9 the XML form. Numbers 0 to 3 of a DateTime and 0 to 2 of a Time exist. A closing date has a C, or a U where
//   CurrReport.Language is 1034, 3079, 2067, 1031, 1043 or 1030; numbers 7 and 9 leave it out. GetFilter and GetFilters write what Format writes, GetView the same as without a
//   region. SetFilter and Evaluate read a date with a two-digit year in the order of the region; with a four-digit year (1949, 2050) after day and month they read
//   the month first when that gives a date, so 05/03/1949, the en-GB text of 5 March, is read as 3 May.
// Probe: every value below observed on BC 28.5 and equal on BC 27.5 (local containers); BC 29.0 by the corpus CI matrix.
// Not measured: other regions, other pairs of a language and a region, format strings, a Time with a length, a DateTime filter outside 1950 to 2049.
// BC versions: 27, 28, 29

// local object: SingleInstance log that hands the region to the report and takes the texts back; the reports cannot return them
codeunit 92153 "RPT Region Dates Log"
{
    SingleInstance = true;

    var
        Region: Text;
        LanguageId: Integer;
        Cells: Text;
        Names: List of [Text];
        Values: List of [Text];

    procedure Start(NewLanguageId: Integer; NewRegion: Text; NewCells: Text)
    begin
        LanguageId := NewLanguageId;
        Region := NewRegion;
        Cells := NewCells;
        Clear(Names);
        Clear(Values);
    end;

    procedure GetRegion(): Text
    begin
        exit(Region);
    end;

    procedure GetLanguageId(): Integer
    begin
        exit(LanguageId);
    end;

    procedure GetCells(): Text
    begin
        exit(Cells);
    end;

    procedure Add(Name: Text; Value: Text)
    begin
        Names.Add(Name);
        Values.Add(Value);
    end;

    procedure ObserveAll(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        for i := 1 to Names.Count() do
            Observer.Observe(Names.Get(i), Values.Get(i));
    end;

    procedure DateTexts(D: Date): Text
    var
        ALTUniversal: Record "ALT Universal";
    begin
        ALTUniversal.SetRange("Date Field", D);
        exit(Format(D) + ' ' + ALTUniversal.GetFilter("Date Field"));
    end;

    procedure Views()
    var
        ALTUniversal: Record "ALT Universal";
    begin
        ALTUniversal.SetRange("Date Field", 20240305D);
        ReadView('date', ALTUniversal, true);
        ALTUniversal.SetRange("Date Field", ClosingDate(20241231D));
        ReadView('closing date', ALTUniversal, true);
        ALTUniversal.SetRange("Date Field", ClosingDate(19490305D));
        ReadView('closing date 1949', ALTUniversal, true);
        ALTUniversal.SetRange("Date Field", 20240101D, ClosingDate(20241231D));
        ReadView('range to a closing date', ALTUniversal, true);
        ALTUniversal.SetFilter("Date Field", '>%1&<>%2', ClosingDate(20231231D), ClosingDate(20241231D));
        ReadView('comparison with closing dates', ALTUniversal, true);
        ALTUniversal.Reset();
        ALTUniversal.SetRange("Time Field", 143015.123T);
        ReadView('time', ALTUniversal, true);
        ALTUniversal.Reset();
        ALTUniversal.SetRange("DateTime Field", CreateDateTime(20240305D, 143015.123T));
        // The view has the DateTime in UTC: its text depends on the time zone of the session and is left out.
        ReadView('datetime', ALTUniversal, false);
    end;

    local procedure ReadView(Name: Text; var ALTUniversal: Record "ALT Universal"; WithView: Boolean)
    var
        ReadBack: Record "ALT Universal";
    begin
        ReadBack.SetView(ALTUniversal.GetView());
        if WithView then
            Add(Name + ' view', ALTUniversal.GetView());
        Add(Name + ' same view', Format(ReadBack.GetView() = ALTUniversal.GetView(), 0, 9));
        Add(Name + ' filter read back', ReadBack.GetFilters());
    end;

    procedure Days(): List of [Date]
    var
        Result: List of [Date];
    begin
        Result.AddRange(DMY2Date(5, 3, 5), DMY2Date(5, 3, 999), 10000305D, 17530305D, 18991231D, 19000305D, 19491231D, 19500101D, 19991231D, 20000305D, 20491231D, 20500101D, 21000305D);
        Result.Add(99990305D);
        exit(Result);
    end;
}

// local object: the report sets the region the log names
report 92154 "RPT Region Dates Setter"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;

    var
        Log: Codeunit "RPT Region Dates Log";
        Got: Text;

    trigger OnPreReport()
    begin
        if Log.GetLanguageId() <> 0 then
            CurrReport.Language := Log.GetLanguageId();
        if Log.GetRegion() <> '' then
            CurrReport.FormatRegion := Log.GetRegion();
        Measure();
    end;

    procedure Measure()
    begin
        case Log.GetCells() of
            'DateYears':
                DateYears();
            'DateTimeYears':
                DateTimeYears();
            'DateNumbers':
                DateNumbers();
            'DateTimeNumbers':
                DateTimeNumbers();
            'TimeNumbers':
                TimeNumbers();
            'ClosingDates':
                ClosingDates();
            'DateFilters':
                DateFilters();
            'TimeFilters':
                TimeFilters();
            'Milliseconds':
                Milliseconds();
            'Evaluates':
                Evaluates();
            'OldYears':
                OldYears();
            'Callers':
                Callers();
            'XmlPort':
                ExportValues();
            'Views':
                Log.Views();
        end;
    end;

    local procedure DateFilters()
    var
        D: Date;
        Days: List of [Date];
    begin
        Days.AddRange(19490305D, 20240305D, 20310305D, 20350305D, 20381213D, 20390305D, 20490305D, 20500305D);
        foreach D in Days do
            DateFilter(Format(D, 0, 9), D, D);
        DateFilter('closing 2024', ClosingDate(20241231D), ClosingDate(20241231D));
        DateFilter('closing 2035', ClosingDate(20351231D), ClosingDate(20351231D));
        DateFilter('closing 1949', ClosingDate(19491231D), ClosingDate(19491231D));
        DateFilter('range', 20240305D, 20350407D);
    end;

    local procedure DateFilter(Name: Text; FromDate: Date; ToDate: Date)
    var
        ALTUniversal: Record "ALT Universal";
        ReadBack: Record "ALT Universal";
    begin
        ALTUniversal.SetRange("Date Field", FromDate, ToDate);
        Log.Add(Name + ' texts', ALTUniversal.GetFilter("Date Field") + ' # ' + ALTUniversal.GetFilters() + ' # ' + ALTUniversal.GetView());
        if TrySetFilter(ReadBack, ReadBack.FieldNo("Date Field"), ALTUniversal.GetFilter("Date Field")) then
            Log.Add(Name + ' read back', Format(ReadBack.GetRangeMin("Date Field"), 0, 9) + ' ' + Format(ReadBack.GetRangeMax("Date Field"), 0, 9) + ' ' + ReadBack.GetFilter("Date Field"))
        else
            Log.Add(Name + ' read back', 'error ' + GetLastErrorCode());
    end;

    local procedure TimeFilters()
    begin
        DateTimeFilter('minute', CreateDateTime(20350305D, 143000T));
        DateTimeFilter('milliseconds', CreateDateTime(20350305D, 143015.123T));
        DateTimeFilter('half a second', CreateDateTime(20240305D, 090507.5T));
        DateTimeFilter('last second', CreateDateTime(20240305D, 235959T));
        TimeFilter('second', 090507T);
        TimeFilter('milliseconds', 143015.123T);
        TimeFilter('half a second', 090507.5T);
    end;

    local procedure DateTimeFilter(Name: Text; Value: DateTime)
    var
        ALTUniversal: Record "ALT Universal";
        ReadBack: Record "ALT Universal";
    begin
        ALTUniversal.SetRange("DateTime Field", Value);
        // GetView writes a DateTime in UTC: its text depends on the time zone of the session and is left out.
        Log.Add('DateTime ' + Name + ' texts', ALTUniversal.GetFilter("DateTime Field") + ' # ' + ALTUniversal.GetFilters());
        if TrySetFilter(ReadBack, ReadBack.FieldNo("DateTime Field"), ALTUniversal.GetFilter("DateTime Field")) then
            Log.Add('DateTime ' + Name + ' read back', Format(ReadBack.GetRangeMin("DateTime Field") = Value) + ' ' + Format(DT2Date(ReadBack.GetRangeMin("DateTime Field")), 0, 9))
        else
            Log.Add('DateTime ' + Name + ' read back', 'error ' + GetLastErrorCode());
    end;

    local procedure TimeFilter(Name: Text; Value: Time)
    var
        ALTUniversal: Record "ALT Universal";
        ReadBack: Record "ALT Universal";
    begin
        ALTUniversal.SetRange("Time Field", Value);
        Log.Add('Time ' + Name + ' texts', ALTUniversal.GetFilter("Time Field") + ' # ' + ALTUniversal.GetFilters() + ' # ' + ALTUniversal.GetView());
        if TrySetFilter(ReadBack, ReadBack.FieldNo("Time Field"), ALTUniversal.GetFilter("Time Field")) then
            Log.Add('Time ' + Name + ' read back', Format(ReadBack.GetRangeMin("Time Field"), 0, 9) + ' ' + Format(ReadBack.GetRangeMax("Time Field"), 0, 9))
        else
            Log.Add('Time ' + Name + ' read back', 'error ' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TrySetFilter(var ALTUniversal: Record "ALT Universal"; FieldNumber: Integer; FilterText: Text)
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(ALTUniversal);
        RecRef.Field(FieldNumber).SetFilter(FilterText);
        RecRef.SetTable(ALTUniversal);
    end;

    local procedure Milliseconds()
    var
        T: Time;
        Times: List of [Time];
    begin
        Times.AddRange(143015.5T, 143015.12T, 143015.05T, 143015.007T, 143015.120T, 000000.001T);
        foreach T in Times do
            Log.Add(Format(T, 0, 9), Format(T) + ' # ' + Format(T, 0, 1) + ' # ' + Format(T, 0, 2) + ' # ' + Format(CreateDateTime(20240305D, T)) + ' # ' + Format(CreateDateTime(20240305D, T), 0, 1) + ' # ' + Format(CreateDateTime(20240305D, T), 0, 3));
    end;

    local procedure Evaluates()
    begin
        EvaluateNumbers('1949', 19491231D);
        EvaluateNumbers('1949 both ways', 19490305D);
        EvaluateNumbers('2024', 20240305D);
        EvaluateNumbers('2050', 20501231D);
        EvaluateNumbers('closing 2024', ClosingDate(20241231D));
    end;

    local procedure EvaluateNumbers(Name: Text; Value: Date)
    var
        Result: Date;
        Number: Integer;
    begin
        for Number := 0 to 7 do begin
            Result := 20200202D;
            Log.Add(Name + ' number ' + Format(Number), Format(Evaluate(Result, Format(Value, 0, Number)), 0, 9) + ' ' + Format(Result, 0, 9) + ' ' + Format(Result));
        end;
    end;

    local procedure OldYears()
    begin
        Numbers('5', DMY2Date(5, 3, 5));
        Numbers('999', DMY2Date(5, 3, 999));
        Numbers('1000', 10000305D);
        Numbers('9999', 99990305D);
        Numbers('5 closing', ClosingDate(DMY2Date(5, 3, 5)));
        Numbers('999 closing', ClosingDate(DMY2Date(5, 3, 999)));
    end;

    local procedure Callers()
    var
        Other: Report "RPT Region Dates Setter";
        D: Date;
        Days: List of [Date];
    begin
        Days.AddRange(19490305D, 20240305D, 20350305D, 20450305D);
        foreach D in Days do begin
            Log.Add('codeunit ' + Format(D, 0, 9), Log.DateTexts(D));
            Log.Add('report variable ' + Format(D, 0, 9), Other.DateTexts(D));
        end;
    end;

    procedure DateTexts(D: Date): Text
    var
        ALTUniversal: Record "ALT Universal";
    begin
        ALTUniversal.SetRange("Date Field", D);
        exit(Format(D) + ' ' + ALTUniversal.GetFilter("Date Field"));
    end;

    local procedure ExportValues()
    var
        LegacyBlob: Codeunit "Temp Blob";
        XmlBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        LegacyBlob.CreateOutStream(OutS);
        Xmlport.Export(Xmlport::"RPT Region Dates Export", OutS);
        AddXml('FormatEvaluate Legacy', LegacyBlob);
        XmlBlob.CreateOutStream(OutS);
        Xmlport.Export(Xmlport::"RPT Region Dates Export Xml", OutS);
        AddXml('FormatEvaluate Xml', XmlBlob);
    end;

    local procedure AddXml(Name: Text; var TempBlob: Codeunit "Temp Blob")
    var
        InS: InStream;
        Line: Text;
        Xml: Text;
    begin
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Xml += Line.Trim();
        end;
        Log.Add(Name, CopyStr(Xml, StrPos(Xml, '<Root>')));
    end;

    local procedure DateYears()
    var
        ALTUniversal: Record "ALT Universal";
        D: Date;
    begin
        foreach D in Log.Days() do begin
            ALTUniversal.SetRange("Date Field", D);
            Log.Add(Format(D, 0, 9), Format(D) + ' ' + StrSubstNo('%1', D) + ' ' + ALTUniversal.GetFilter("Date Field"));
        end;
    end;

    local procedure DateTimeYears()
    var
        D: Date;
    begin
        foreach D in Log.Days() do
            if D >= 17530305D then
                Log.Add(Format(D, 0, 9), Format(CreateDateTime(D, 090507T)));
    end;

    local procedure DateNumbers()
    begin
        Numbers('1949', 19491231D);
        Numbers('2024', 20240305D);
        Numbers('2050', 20500101D);
    end;

    local procedure DateTimeNumbers()
    begin
        Numbers('1949', CreateDateTime(19491231D, 235959.123T));
        Numbers('2024', CreateDateTime(20240305D, 090507T));
        Numbers('2050', CreateDateTime(20500101D, 000000T));
    end;

    local procedure TimeNumbers()
    begin
        Numbers('morning', 090507T);
        Numbers('afternoon', 143015.123T);
        Numbers('midnight', 000000T);
    end;

    local procedure ClosingDates()
    var
        D: Date;
        Length: Integer;
    begin
        Numbers('1949', ClosingDate(19491231D));
        Numbers('2024', ClosingDate(20241231D));
        Numbers('2050', ClosingDate(20501231D));
        foreach D in Log.Days() do
            if (D = 19491231D) or (D = 20000305D) then
                foreach Length in Lengths() do
                    Log.Add(Format(D, 0, 9) + ' length ' + Format(Length), '[' + Format(D, Length) + ']');
    end;

    local procedure Lengths() Result: List of [Integer]
    begin
        Result.AddRange(3, 8, 9, 10, 12, -3, -12);
    end;

    local procedure Numbers(Name: Text; Value: Variant)
    var
        Number: Integer;
    begin
        for Number := 0 to 9 do
            if TryFormat(Value, Number) then
                Log.Add(Name + ' number ' + Format(Number), '[' + Got + ']')
            else
                Log.Add(Name + ' number ' + Format(Number), 'error ' + GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryFormat(Value: Variant; Number: Integer)
    var
        D: Date;
        DT: DateTime;
        T: Time;
    begin
        case true of
            Value.IsDate():
                begin
                    D := Value;
                    Got := Format(D, 0, Number);
                end;
            Value.IsDateTime():
                begin
                    DT := Value;
                    Got := Format(DT, 0, Number);
                end;
            Value.IsTime():
                begin
                    T := Value;
                    Got := Format(T, 0, Number);
                end;
        end;
    end;
}

// local object: its FormatRegion property is what the tests check
report 92155 "RPT Region Dates De"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;
    FormatRegion = 'de-DE';

    var
        Log: Codeunit "RPT Region Dates Log";
        Got: Text;

    trigger OnPreReport()
    begin
        Measure();
    end;

    local procedure Measure()
    begin
        case Log.GetCells() of
            'DateYears':
                DateYears();
            'DateTimeYears':
                DateTimeYears();
            'DateNumbers':
                DateNumbers();
            'DateTimeNumbers':
                DateTimeNumbers();
            'TimeNumbers':
                TimeNumbers();
            'ClosingDates':
                ClosingDates();
        end;
    end;

    local procedure DateYears()
    var
        ALTUniversal: Record "ALT Universal";
        D: Date;
    begin
        foreach D in Log.Days() do begin
            ALTUniversal.SetRange("Date Field", D);
            Log.Add(Format(D, 0, 9), Format(D) + ' ' + StrSubstNo('%1', D) + ' ' + ALTUniversal.GetFilter("Date Field"));
        end;
    end;

    local procedure DateTimeYears()
    var
        D: Date;
    begin
        foreach D in Log.Days() do
            if D >= 17530305D then
                Log.Add(Format(D, 0, 9), Format(CreateDateTime(D, 090507T)));
    end;

    local procedure DateNumbers()
    begin
        Numbers('1949', 19491231D);
        Numbers('2024', 20240305D);
        Numbers('2050', 20500101D);
    end;

    local procedure DateTimeNumbers()
    begin
        Numbers('1949', CreateDateTime(19491231D, 235959.123T));
        Numbers('2024', CreateDateTime(20240305D, 090507T));
        Numbers('2050', CreateDateTime(20500101D, 000000T));
    end;

    local procedure TimeNumbers()
    begin
        Numbers('morning', 090507T);
        Numbers('afternoon', 143015.123T);
        Numbers('midnight', 000000T);
    end;

    local procedure ClosingDates()
    var
        D: Date;
        Length: Integer;
    begin
        Numbers('1949', ClosingDate(19491231D));
        Numbers('2024', ClosingDate(20241231D));
        Numbers('2050', ClosingDate(20501231D));
        foreach D in Log.Days() do
            if (D = 19491231D) or (D = 20000305D) then
                foreach Length in Lengths() do
                    Log.Add(Format(D, 0, 9) + ' length ' + Format(Length), '[' + Format(D, Length) + ']');
    end;

    local procedure Lengths() Result: List of [Integer]
    begin
        Result.AddRange(3, 8, 9, 10, 12, -3, -12);
    end;

    local procedure Numbers(Name: Text; Value: Variant)
    var
        Number: Integer;
    begin
        for Number := 0 to 9 do
            if TryFormat(Value, Number) then
                Log.Add(Name + ' number ' + Format(Number), '[' + Got + ']')
            else
                Log.Add(Name + ' number ' + Format(Number), 'error ' + GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryFormat(Value: Variant; Number: Integer)
    var
        D: Date;
        DT: DateTime;
        T: Time;
    begin
        case true of
            Value.IsDate():
                begin
                    D := Value;
                    Got := Format(D, 0, Number);
                end;
            Value.IsDateTime():
                begin
                    DT := Value;
                    Got := Format(DT, 0, Number);
                end;
            Value.IsTime():
                begin
                    T := Value;
                    Got := Format(T, 0, Number);
                end;
        end;
    end;
}

// local object: its FormatRegion property is what the tests check
report 92156 "RPT Region Dates Zz"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;
    FormatRegion = 'zz-ZZ';

    var
        Log: Codeunit "RPT Region Dates Log";
        Got: Text;

    trigger OnPreReport()
    begin
        Measure();
    end;

    local procedure Measure()
    begin
        case Log.GetCells() of
            'DateYears':
                DateYears();
            'DateTimeYears':
                DateTimeYears();
            'DateNumbers':
                DateNumbers();
            'DateTimeNumbers':
                DateTimeNumbers();
            'TimeNumbers':
                TimeNumbers();
            'ClosingDates':
                ClosingDates();
        end;
    end;

    local procedure DateYears()
    var
        ALTUniversal: Record "ALT Universal";
        D: Date;
    begin
        foreach D in Log.Days() do begin
            ALTUniversal.SetRange("Date Field", D);
            Log.Add(Format(D, 0, 9), Format(D) + ' ' + StrSubstNo('%1', D) + ' ' + ALTUniversal.GetFilter("Date Field"));
        end;
    end;

    local procedure DateTimeYears()
    var
        D: Date;
    begin
        foreach D in Log.Days() do
            if D >= 17530305D then
                Log.Add(Format(D, 0, 9), Format(CreateDateTime(D, 090507T)));
    end;

    local procedure DateNumbers()
    begin
        Numbers('1949', 19491231D);
        Numbers('2024', 20240305D);
        Numbers('2050', 20500101D);
    end;

    local procedure DateTimeNumbers()
    begin
        Numbers('1949', CreateDateTime(19491231D, 235959.123T));
        Numbers('2024', CreateDateTime(20240305D, 090507T));
        Numbers('2050', CreateDateTime(20500101D, 000000T));
    end;

    local procedure TimeNumbers()
    begin
        Numbers('morning', 090507T);
        Numbers('afternoon', 143015.123T);
        Numbers('midnight', 000000T);
    end;

    local procedure ClosingDates()
    var
        D: Date;
        Length: Integer;
    begin
        Numbers('1949', ClosingDate(19491231D));
        Numbers('2024', ClosingDate(20241231D));
        Numbers('2050', ClosingDate(20501231D));
        foreach D in Log.Days() do
            if (D = 19491231D) or (D = 20000305D) then
                foreach Length in Lengths() do
                    Log.Add(Format(D, 0, 9) + ' length ' + Format(Length), '[' + Format(D, Length) + ']');
    end;

    local procedure Lengths() Result: List of [Integer]
    begin
        Result.AddRange(3, 8, 9, 10, 12, -3, -12);
    end;

    local procedure Numbers(Name: Text; Value: Variant)
    var
        Number: Integer;
    begin
        for Number := 0 to 9 do
            if TryFormat(Value, Number) then
                Log.Add(Name + ' number ' + Format(Number), '[' + Got + ']')
            else
                Log.Add(Name + ' number ' + Format(Number), 'error ' + GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryFormat(Value: Variant; Number: Integer)
    var
        D: Date;
        DT: DateTime;
        T: Time;
    begin
        case true of
            Value.IsDate():
                begin
                    D := Value;
                    Got := Format(D, 0, Number);
                end;
            Value.IsDateTime():
                begin
                    DT := Value;
                    Got := Format(DT, 0, Number);
                end;
            Value.IsTime():
                begin
                    T := Value;
                    Got := Format(T, 0, Number);
                end;
        end;
    end;
}

// local object: a dataset with one row for each year, in the region the log names
report 92157 "RPT Region Dates Data"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number);
            column(D; DateVar) { }
            column(S; StampVar) { }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 1, Log.Days().Count());
            end;

            trigger OnAfterGetRecord()
            begin
                DateVar := Log.Days().Get(Number);
                StampVar := 0DT;
                if DateVar >= 17530305D then
                    StampVar := CreateDateTime(DateVar, 090507T);
            end;
        }
    }

    var
        Log: Codeunit "RPT Region Dates Log";
        DateVar: Date;
        StampVar: DateTime;

    trigger OnPreReport()
    begin
        if Log.GetLanguageId() <> 0 then
            CurrReport.Language := Log.GetLanguageId();
        if Log.GetRegion() <> '' then
            CurrReport.FormatRegion := Log.GetRegion();
    end;
}

// local object: its FormatRegion property is what the tests check
report 92161 "RPT Region Dates Gb"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;
    FormatRegion = 'en-GB';

    var
        Setter: Report "RPT Region Dates Setter";

    trigger OnPreReport()
    begin
        Setter.Measure();
    end;
}

// local object: the region of the report that exports decides its texts
xmlport 92159 "RPT Region Dates Export"
{
    Direction = Export;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(ALTUniversal; "ALT Universal")
            {
                UseTemporary = true;
                fieldelement(D; ALTUniversal."Date Field") { }
                fieldelement(DT; ALTUniversal."DateTime Field") { }
                fieldelement(T; ALTUniversal."Time Field") { }
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        ALTUniversal."Entry No." := 1;
        ALTUniversal."Date Field" := 19491231D;
        ALTUniversal."DateTime Field" := CreateDateTime(20240305D, 143015.5T);
        ALTUniversal."Time Field" := 143015.123T;
        ALTUniversal.Insert();
    end;
}

// local object: the region of the report that exports decides its texts
xmlport 92160 "RPT Region Dates Export Xml"
{
    Direction = Export;
    Format = Xml;
    FormatEvaluate = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(ALTUniversal; "ALT Universal")
            {
                UseTemporary = true;
                fieldelement(D; ALTUniversal."Date Field") { }
                fieldelement(DT; ALTUniversal."DateTime Field") { }
                fieldelement(T; ALTUniversal."Time Field") { }
            }
        }
    }

    trigger OnPreXmlPort()
    begin
        ALTUniversal."Entry No." := 1;
        ALTUniversal."Date Field" := 19491231D;
        ALTUniversal."DateTime Field" := CreateDateTime(20240305D, 143015.5T);
        ALTUniversal."Time Field" := 143015.123T;
        ALTUniversal.Insert();
    end;
}

codeunit 92158 "RPT Region Dates Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RPT Region Dates Log";

    local procedure Initialize()
    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
    begin
        FixtureCleanup.Initialize();
    end;

    local procedure Observe(var Observer: Codeunit "Probe Observer"; ReportId: Integer; LanguageId: Integer; Region: Text; Cells: Text)
    begin
        Log.Start(LanguageId, Region, Cells);
        Report.Run(ReportId, false);
        Log.ObserveAll(Observer);
    end;

    // The columns of each row of the dataset.
    local procedure ObserveColumns(var Observer: Codeunit "Probe Observer"; LanguageId: Integer; Region: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        D: Date;
        Line: Text;
        Xml: Text;
        Row: Integer;
    begin
        Log.Start(LanguageId, Region, '');
        TempBlob.CreateOutStream(OutS);
        Report.SaveAs(Report::"RPT Region Dates Data", '', ReportFormat::Xml, OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Xml += Line.Trim();
        end;
        foreach D in Log.Days() do begin
            Row += 1;
            Observer.Observe(Format(D, 0, 9), Between(Xml, 'name="D"', Row) + '#' + Between(Xml, 'name="S"', Row));
        end;
    end;

    // The value of the column with the attribute Name in the row Row.
    local procedure Between(Xml: Text; Name: Text; Row: Integer): Text
    var
        Part: Text;
    begin
        Part := Xml.Split(Name).Get(Row + 1);
        Part := CopyStr(Part, StrPos(Part, '>') + 1);
        exit(CopyStr(Part, 1, StrPos(Part, '<') - 1));
    end;

    [Test]
    procedure Setter_deDE_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, after CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-DE', 'DateYears');
        Observer.Expect('0005-03-05', '05.03.0005 05.03.0005 05.03.0005');
        Observer.Expect('0999-03-05', '05.03.0999 05.03.0999 05.03.0999');
        Observer.Expect('1000-03-05', '05.03.1000 05.03.1000 05.03.1000');
        Observer.Expect('1753-03-05', '05.03.1753 05.03.1753 05.03.1753');
        Observer.Expect('1899-12-31', '31.12.1899 31.12.1899 31.12.1899');
        Observer.Expect('1900-03-05', '05.03.1900 05.03.1900 05.03.1900');
        Observer.Expect('1949-12-31', '31.12.1949 31.12.1949 31.12.1949');
        Observer.Expect('1950-01-01', '01.01.50 01.01.50 01.01.50');
        Observer.Expect('1999-12-31', '31.12.99 31.12.99 31.12.99');
        Observer.Expect('2000-03-05', '05.03.00 05.03.00 05.03.00');
        Observer.Expect('2049-12-31', '31.12.49 31.12.49 31.12.49');
        Observer.Expect('2050-01-01', '01.01.2050 01.01.2050 01.01.2050');
        Observer.Expect('2100-03-05', '05.03.2100 05.03.2100 05.03.2100');
        Observer.Expect('9999-03-05', '05.03.9999 05.03.9999 05.03.9999');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deDE_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, after CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-DE', 'DateTimeYears');
        Observer.Expect('1753-03-05', '05.03.1753 09:05');
        Observer.Expect('1899-12-31', '31.12.1899 09:05');
        Observer.Expect('1900-03-05', '05.03.1900 09:05');
        Observer.Expect('1949-12-31', '31.12.1949 09:05');
        Observer.Expect('1950-01-01', '01.01.50 09:05');
        Observer.Expect('1999-12-31', '31.12.99 09:05');
        Observer.Expect('2000-03-05', '05.03.00 09:05');
        Observer.Expect('2049-12-31', '31.12.49 09:05');
        Observer.Expect('2050-01-01', '01.01.2050 09:05');
        Observer.Expect('2100-03-05', '05.03.2100 09:05');
        Observer.Expect('9999-03-05', '05.03.9999 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deDE_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-DE', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31.12.1949]');
        Observer.Expect('1949 number 1', '[31.12.1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949.12.31]');
        Observer.Expect('1949 number 4', '[31. December 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31. Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05.03.24]');
        Observer.Expect('2024 number 1', '[05.03.24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24.03.05]');
        Observer.Expect('2024 number 4', '[5. March 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5. Mar 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01.01.2050]');
        Observer.Expect('2050 number 1', '[01.01.2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050.01.01]');
        Observer.Expect('2050 number 4', '[1. January 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1. Jan 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deDE_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-DE', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31.12.1949 23:59]');
        Observer.Expect('1949 number 1', '[31.12.1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31.12.1949 23:59]');
        Observer.Expect('1949 number 3', '[31.12.1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05.03.24 09:05]');
        Observer.Expect('2024 number 1', '[05.03.24 09:05:07]');
        Observer.Expect('2024 number 2', '[05.03.24 09:05]');
        Observer.Expect('2024 number 3', '[05.03.24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01.01.2050 00:00]');
        Observer.Expect('2050 number 1', '[01.01.2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01.01.2050 00:00]');
        Observer.Expect('2050 number 3', '[01.01.2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deDE_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, after CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-DE', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deDE_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, after CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-DE', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C31.12.1949]');
        Observer.Expect('1949 number 1', '[C31.12.1949]');
        Observer.Expect('1949 number 2', '[31121949CD]');
        Observer.Expect('1949 number 3', '[C1949.12.31]');
        Observer.Expect('1949 number 4', '[C31. December 1949]');
        Observer.Expect('1949 number 5', '[C31121949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[31. Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C31.12.24]');
        Observer.Expect('2024 number 1', '[C31.12.24]');
        Observer.Expect('2024 number 2', '[311224CD]');
        Observer.Expect('2024 number 3', '[C24.12.31]');
        Observer.Expect('2024 number 4', '[C31. December 2024]');
        Observer.Expect('2024 number 5', '[C311224]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[31. Dec 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C31.12.2050]');
        Observer.Expect('2050 number 1', '[C31.12.2050]');
        Observer.Expect('2050 number 2', '[31122050CD]');
        Observer.Expect('2050 number 3', '[C2050.12.31]');
        Observer.Expect('2050 number 4', '[C31. December 2050]');
        Observer.Expect('2050 number 5', '[C31122050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[31. Dec 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31.]');
        Observer.Expect('1949-12-31 length 8', '[31.12.19]');
        Observer.Expect('1949-12-31 length 9', '[31.12.194]');
        Observer.Expect('1949-12-31 length 10', '[31.12.1949]');
        Observer.Expect('1949-12-31 length 12', '[  31.12.1949]');
        Observer.Expect('1949-12-31 length -3', '[31.]');
        Observer.Expect('1949-12-31 length -12', '[31.12.1949]');
        Observer.Expect('2000-03-05 length 3', '[05.]');
        Observer.Expect('2000-03-05 length 8', '[05.03.00]');
        Observer.Expect('2000-03-05 length 9', '[ 05.03.00]');
        Observer.Expect('2000-03-05 length 10', '[  05.03.00]');
        Observer.Expect('2000-03-05 length 12', '[    05.03.00]');
        Observer.Expect('2000-03-05 length -3', '[05.]');
        Observer.Expect('2000-03-05 length -12', '[05.03.00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deDE_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, after CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 0, 'de-DE');
        Observer.Expect('0005-03-05', '05.03.0005#');
        Observer.Expect('0999-03-05', '05.03.0999#');
        Observer.Expect('1000-03-05', '05.03.1000#');
        Observer.Expect('1753-03-05', '05.03.1753#05.03.1753 09:05:07');
        Observer.Expect('1899-12-31', '31.12.1899#31.12.1899 09:05:07');
        Observer.Expect('1900-03-05', '05.03.1900#05.03.1900 09:05:07');
        Observer.Expect('1949-12-31', '31.12.1949#31.12.1949 09:05:07');
        Observer.Expect('1950-01-01', '01.01.1950#01.01.1950 09:05:07');
        Observer.Expect('1999-12-31', '31.12.1999#31.12.1999 09:05:07');
        Observer.Expect('2000-03-05', '05.03.2000#05.03.2000 09:05:07');
        Observer.Expect('2049-12-31', '31.12.2049#31.12.2049 09:05:07');
        Observer.Expect('2050-01-01', '01.01.2050#01.01.2050 09:05:07');
        Observer.Expect('2100-03-05', '05.03.2100#05.03.2100 09:05:07');
        Observer.Expect('9999-03-05', '05.03.9999#05.03.9999 09:05:07');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enGB_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, after CurrReport.FormatRegion := 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-GB', 'DateYears');
        Observer.Expect('0005-03-05', '05/03/0005 05/03/0005 05/03/0005');
        Observer.Expect('0999-03-05', '05/03/0999 05/03/0999 05/03/0999');
        Observer.Expect('1000-03-05', '05/03/1000 05/03/1000 05/03/1000');
        Observer.Expect('1753-03-05', '05/03/1753 05/03/1753 05/03/1753');
        Observer.Expect('1899-12-31', '31/12/1899 31/12/1899 31/12/1899');
        Observer.Expect('1900-03-05', '05/03/1900 05/03/1900 05/03/1900');
        Observer.Expect('1949-12-31', '31/12/1949 31/12/1949 31/12/1949');
        Observer.Expect('1950-01-01', '01/01/50 01/01/50 01/01/50');
        Observer.Expect('1999-12-31', '31/12/99 31/12/99 31/12/99');
        Observer.Expect('2000-03-05', '05/03/00 05/03/00 05/03/00');
        Observer.Expect('2049-12-31', '31/12/49 31/12/49 31/12/49');
        Observer.Expect('2050-01-01', '01/01/2050 01/01/2050 01/01/2050');
        Observer.Expect('2100-03-05', '05/03/2100 05/03/2100 05/03/2100');
        Observer.Expect('9999-03-05', '05/03/9999 05/03/9999 05/03/9999');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enGB_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, after CurrReport.FormatRegion := 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-GB', 'DateTimeYears');
        Observer.Expect('1753-03-05', '05/03/1753 09:05');
        Observer.Expect('1899-12-31', '31/12/1899 09:05');
        Observer.Expect('1900-03-05', '05/03/1900 09:05');
        Observer.Expect('1949-12-31', '31/12/1949 09:05');
        Observer.Expect('1950-01-01', '01/01/50 09:05');
        Observer.Expect('1999-12-31', '31/12/99 09:05');
        Observer.Expect('2000-03-05', '05/03/00 09:05');
        Observer.Expect('2049-12-31', '31/12/49 09:05');
        Observer.Expect('2050-01-01', '01/01/2050 09:05');
        Observer.Expect('2100-03-05', '05/03/2100 09:05');
        Observer.Expect('9999-03-05', '05/03/9999 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enGB_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-GB', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949]');
        Observer.Expect('1949 number 1', '[31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949/12/31]');
        Observer.Expect('1949 number 4', '[31 December 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31 Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05/03/24]');
        Observer.Expect('2024 number 1', '[05/03/24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24/03/05]');
        Observer.Expect('2024 number 4', '[05 March 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 05 Mar 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01/01/2050]');
        Observer.Expect('2050 number 1', '[01/01/2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050/01/01]');
        Observer.Expect('2050 number 4', '[01 January 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 01 Jan 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enGB_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-GB', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 1', '[31/12/1949 23:59:59.123]');
        Observer.Expect('1949 number 2', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 3', '[31/12/1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05/03/24 09:05]');
        Observer.Expect('2024 number 1', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 2', '[05/03/24 09:05]');
        Observer.Expect('2024 number 3', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 1', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 3', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enGB_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, after CurrReport.FormatRegion := 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-GB', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15.123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enGB_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, after CurrReport.FormatRegion := 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-GB', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C31/12/1949]');
        Observer.Expect('1949 number 1', '[C31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949CD]');
        Observer.Expect('1949 number 3', '[C1949/12/31]');
        Observer.Expect('1949 number 4', '[C31 December 1949]');
        Observer.Expect('1949 number 5', '[C31121949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[31 Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C31/12/24]');
        Observer.Expect('2024 number 1', '[C31/12/24]');
        Observer.Expect('2024 number 2', '[311224CD]');
        Observer.Expect('2024 number 3', '[C24/12/31]');
        Observer.Expect('2024 number 4', '[C31 December 2024]');
        Observer.Expect('2024 number 5', '[C311224]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[31 Dec 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C31/12/2050]');
        Observer.Expect('2050 number 1', '[C31/12/2050]');
        Observer.Expect('2050 number 2', '[31122050CD]');
        Observer.Expect('2050 number 3', '[C2050/12/31]');
        Observer.Expect('2050 number 4', '[C31 December 2050]');
        Observer.Expect('2050 number 5', '[C31122050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[31 Dec 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31/]');
        Observer.Expect('1949-12-31 length 8', '[31/12/19]');
        Observer.Expect('1949-12-31 length 9', '[31/12/194]');
        Observer.Expect('1949-12-31 length 10', '[31/12/1949]');
        Observer.Expect('1949-12-31 length 12', '[  31/12/1949]');
        Observer.Expect('1949-12-31 length -3', '[31/]');
        Observer.Expect('1949-12-31 length -12', '[31/12/1949]');
        Observer.Expect('2000-03-05 length 3', '[05/]');
        Observer.Expect('2000-03-05 length 8', '[05/03/00]');
        Observer.Expect('2000-03-05 length 9', '[ 05/03/00]');
        Observer.Expect('2000-03-05 length 10', '[  05/03/00]');
        Observer.Expect('2000-03-05 length 12', '[    05/03/00]');
        Observer.Expect('2000-03-05 length -3', '[05/]');
        Observer.Expect('2000-03-05 length -12', '[05/03/00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enGB_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, after CurrReport.FormatRegion := 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 0, 'en-GB');
        Observer.Expect('0005-03-05', '05/03/0005#');
        Observer.Expect('0999-03-05', '05/03/0999#');
        Observer.Expect('1000-03-05', '05/03/1000#');
        Observer.Expect('1753-03-05', '05/03/1753#05/03/1753 09:05:07');
        Observer.Expect('1899-12-31', '31/12/1899#31/12/1899 09:05:07');
        Observer.Expect('1900-03-05', '05/03/1900#05/03/1900 09:05:07');
        Observer.Expect('1949-12-31', '31/12/1949#31/12/1949 09:05:07');
        Observer.Expect('1950-01-01', '01/01/1950#01/01/1950 09:05:07');
        Observer.Expect('1999-12-31', '31/12/1999#31/12/1999 09:05:07');
        Observer.Expect('2000-03-05', '05/03/2000#05/03/2000 09:05:07');
        Observer.Expect('2049-12-31', '31/12/2049#31/12/2049 09:05:07');
        Observer.Expect('2050-01-01', '01/01/2050#01/01/2050 09:05:07');
        Observer.Expect('2100-03-05', '05/03/2100#05/03/2100 09:05:07');
        Observer.Expect('9999-03-05', '05/03/9999#05/03/9999 09:05:07');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frFR_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, after CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'fr-FR', 'DateYears');
        Observer.Expect('0005-03-05', '05/03/0005 05/03/0005 05/03/0005');
        Observer.Expect('0999-03-05', '05/03/0999 05/03/0999 05/03/0999');
        Observer.Expect('1000-03-05', '05/03/1000 05/03/1000 05/03/1000');
        Observer.Expect('1753-03-05', '05/03/1753 05/03/1753 05/03/1753');
        Observer.Expect('1899-12-31', '31/12/1899 31/12/1899 31/12/1899');
        Observer.Expect('1900-03-05', '05/03/1900 05/03/1900 05/03/1900');
        Observer.Expect('1949-12-31', '31/12/1949 31/12/1949 31/12/1949');
        Observer.Expect('1950-01-01', '01/01/50 01/01/50 01/01/50');
        Observer.Expect('1999-12-31', '31/12/99 31/12/99 31/12/99');
        Observer.Expect('2000-03-05', '05/03/00 05/03/00 05/03/00');
        Observer.Expect('2049-12-31', '31/12/49 31/12/49 31/12/49');
        Observer.Expect('2050-01-01', '01/01/2050 01/01/2050 01/01/2050');
        Observer.Expect('2100-03-05', '05/03/2100 05/03/2100 05/03/2100');
        Observer.Expect('9999-03-05', '05/03/9999 05/03/9999 05/03/9999');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frFR_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, after CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'fr-FR', 'DateTimeYears');
        Observer.Expect('1753-03-05', '05/03/1753 09:05');
        Observer.Expect('1899-12-31', '31/12/1899 09:05');
        Observer.Expect('1900-03-05', '05/03/1900 09:05');
        Observer.Expect('1949-12-31', '31/12/1949 09:05');
        Observer.Expect('1950-01-01', '01/01/50 09:05');
        Observer.Expect('1999-12-31', '31/12/99 09:05');
        Observer.Expect('2000-03-05', '05/03/00 09:05');
        Observer.Expect('2049-12-31', '31/12/49 09:05');
        Observer.Expect('2050-01-01', '01/01/2050 09:05');
        Observer.Expect('2100-03-05', '05/03/2100 09:05');
        Observer.Expect('9999-03-05', '05/03/9999 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frFR_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'fr-FR', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949]');
        Observer.Expect('1949 number 1', '[31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949/12/31]');
        Observer.Expect('1949 number 4', '[31 December 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31 Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05/03/24]');
        Observer.Expect('2024 number 1', '[05/03/24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24/03/05]');
        Observer.Expect('2024 number 4', '[5 March 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5 Mar 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01/01/2050]');
        Observer.Expect('2050 number 1', '[01/01/2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050/01/01]');
        Observer.Expect('2050 number 4', '[1 January 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1 Jan 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frFR_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'fr-FR', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 1', '[31/12/1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 3', '[31/12/1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05/03/24 09:05]');
        Observer.Expect('2024 number 1', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 2', '[05/03/24 09:05]');
        Observer.Expect('2024 number 3', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 1', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 3', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frFR_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, after CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'fr-FR', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frFR_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, after CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'fr-FR', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C31/12/1949]');
        Observer.Expect('1949 number 1', '[C31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949CD]');
        Observer.Expect('1949 number 3', '[C1949/12/31]');
        Observer.Expect('1949 number 4', '[C31 December 1949]');
        Observer.Expect('1949 number 5', '[C31121949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[31 Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C31/12/24]');
        Observer.Expect('2024 number 1', '[C31/12/24]');
        Observer.Expect('2024 number 2', '[311224CD]');
        Observer.Expect('2024 number 3', '[C24/12/31]');
        Observer.Expect('2024 number 4', '[C31 December 2024]');
        Observer.Expect('2024 number 5', '[C311224]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[31 Dec 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C31/12/2050]');
        Observer.Expect('2050 number 1', '[C31/12/2050]');
        Observer.Expect('2050 number 2', '[31122050CD]');
        Observer.Expect('2050 number 3', '[C2050/12/31]');
        Observer.Expect('2050 number 4', '[C31 December 2050]');
        Observer.Expect('2050 number 5', '[C31122050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[31 Dec 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31/]');
        Observer.Expect('1949-12-31 length 8', '[31/12/19]');
        Observer.Expect('1949-12-31 length 9', '[31/12/194]');
        Observer.Expect('1949-12-31 length 10', '[31/12/1949]');
        Observer.Expect('1949-12-31 length 12', '[  31/12/1949]');
        Observer.Expect('1949-12-31 length -3', '[31/]');
        Observer.Expect('1949-12-31 length -12', '[31/12/1949]');
        Observer.Expect('2000-03-05 length 3', '[05/]');
        Observer.Expect('2000-03-05 length 8', '[05/03/00]');
        Observer.Expect('2000-03-05 length 9', '[ 05/03/00]');
        Observer.Expect('2000-03-05 length 10', '[  05/03/00]');
        Observer.Expect('2000-03-05 length 12', '[    05/03/00]');
        Observer.Expect('2000-03-05 length -3', '[05/]');
        Observer.Expect('2000-03-05 length -12', '[05/03/00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frFR_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, after CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 0, 'fr-FR');
        Observer.Expect('0005-03-05', '05/03/0005#');
        Observer.Expect('0999-03-05', '05/03/0999#');
        Observer.Expect('1000-03-05', '05/03/1000#');
        Observer.Expect('1753-03-05', '05/03/1753#05/03/1753 09:05:07');
        Observer.Expect('1899-12-31', '31/12/1899#31/12/1899 09:05:07');
        Observer.Expect('1900-03-05', '05/03/1900#05/03/1900 09:05:07');
        Observer.Expect('1949-12-31', '31/12/1949#31/12/1949 09:05:07');
        Observer.Expect('1950-01-01', '01/01/1950#01/01/1950 09:05:07');
        Observer.Expect('1999-12-31', '31/12/1999#31/12/1999 09:05:07');
        Observer.Expect('2000-03-05', '05/03/2000#05/03/2000 09:05:07');
        Observer.Expect('2049-12-31', '31/12/2049#31/12/2049 09:05:07');
        Observer.Expect('2050-01-01', '01/01/2050#01/01/2050 09:05:07');
        Observer.Expect('2100-03-05', '05/03/2100#05/03/2100 09:05:07');
        Observer.Expect('9999-03-05', '05/03/9999#05/03/9999 09:05:07');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_jaJP_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, after CurrReport.FormatRegion := 'ja-JP'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'ja-JP', 'DateYears');
        Observer.Expect('0005-03-05', '0005/03/05 0005/03/05 0005/03/05');
        Observer.Expect('0999-03-05', '0999/03/05 0999/03/05 0999/03/05');
        Observer.Expect('1000-03-05', '1000/03/05 1000/03/05 1000/03/05');
        Observer.Expect('1753-03-05', '1753/03/05 1753/03/05 1753/03/05');
        Observer.Expect('1899-12-31', '1899/12/31 1899/12/31 1899/12/31');
        Observer.Expect('1900-03-05', '1900/03/05 1900/03/05 1900/03/05');
        Observer.Expect('1949-12-31', '1949/12/31 1949/12/31 1949/12/31');
        Observer.Expect('1950-01-01', '50/01/01 50/01/01 50/01/01');
        Observer.Expect('1999-12-31', '99/12/31 99/12/31 99/12/31');
        Observer.Expect('2000-03-05', '00/03/05 00/03/05 00/03/05');
        Observer.Expect('2049-12-31', '49/12/31 49/12/31 49/12/31');
        Observer.Expect('2050-01-01', '2050/01/01 2050/01/01 2050/01/01');
        Observer.Expect('2100-03-05', '2100/03/05 2100/03/05 2100/03/05');
        Observer.Expect('9999-03-05', '9999/03/05 9999/03/05 9999/03/05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_jaJP_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, after CurrReport.FormatRegion := 'ja-JP'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'ja-JP', 'DateTimeYears');
        Observer.Expect('1753-03-05', '1753/03/05 09:05');
        Observer.Expect('1899-12-31', '1899/12/31 09:05');
        Observer.Expect('1900-03-05', '1900/03/05 09:05');
        Observer.Expect('1949-12-31', '1949/12/31 09:05');
        Observer.Expect('1950-01-01', '50/01/01 09:05');
        Observer.Expect('1999-12-31', '99/12/31 09:05');
        Observer.Expect('2000-03-05', '00/03/05 09:05');
        Observer.Expect('2049-12-31', '49/12/31 09:05');
        Observer.Expect('2050-01-01', '2050/01/01 09:05');
        Observer.Expect('2100-03-05', '2100/03/05 09:05');
        Observer.Expect('9999-03-05', '9999/03/05 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_jaJP_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'ja-JP'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'ja-JP', 'DateNumbers');
        Observer.Expect('1949 number 0', '[1949/12/31]');
        Observer.Expect('1949 number 1', '[1949/12/31]');
        Observer.Expect('1949 number 2', '[19491231D]');
        Observer.Expect('1949 number 3', '[1949/12/31]');
        Observer.Expect('1949 number 4', '[1949年12月31日]');
        Observer.Expect('1949 number 5', '[19491231]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[1949年12月31日]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[24/03/05]');
        Observer.Expect('2024 number 1', '[24/03/05]');
        Observer.Expect('2024 number 2', '[240305D]');
        Observer.Expect('2024 number 3', '[24/03/05]');
        Observer.Expect('2024 number 4', '[2024年3月5日]');
        Observer.Expect('2024 number 5', '[240305]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[2024年3月5日]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[2050/01/01]');
        Observer.Expect('2050 number 1', '[2050/01/01]');
        Observer.Expect('2050 number 2', '[20500101D]');
        Observer.Expect('2050 number 3', '[2050/01/01]');
        Observer.Expect('2050 number 4', '[2050年1月1日]');
        Observer.Expect('2050 number 5', '[20500101]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[2050年1月1日]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_jaJP_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'ja-JP'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'ja-JP', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[1949/12/31 23:59]');
        Observer.Expect('1949 number 1', '[1949/12/31 23:59:59.123]');
        Observer.Expect('1949 number 2', '[1949/12/31 23:59]');
        Observer.Expect('1949 number 3', '[1949/12/31 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[24/03/05 09:05]');
        Observer.Expect('2024 number 1', '[24/03/05 09:05:07]');
        Observer.Expect('2024 number 2', '[24/03/05 09:05]');
        Observer.Expect('2024 number 3', '[24/03/05 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[2050/01/01 00:00]');
        Observer.Expect('2050 number 1', '[2050/01/01 00:00:00]');
        Observer.Expect('2050 number 2', '[2050/01/01 00:00]');
        Observer.Expect('2050 number 3', '[2050/01/01 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_jaJP_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, after CurrReport.FormatRegion := 'ja-JP'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'ja-JP', 'TimeNumbers');
        Observer.Expect('morning number 0', '[ 9:05:07]');
        Observer.Expect('morning number 1', '[ 9:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15.123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[ 0:00:00]');
        Observer.Expect('midnight number 1', '[ 0:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_jaJP_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, after CurrReport.FormatRegion := 'ja-JP'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'ja-JP', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C1949/12/31]');
        Observer.Expect('1949 number 1', '[C1949/12/31]');
        Observer.Expect('1949 number 2', '[19491231CD]');
        Observer.Expect('1949 number 3', '[C1949/12/31]');
        Observer.Expect('1949 number 4', '[1949年12月C31日]');
        Observer.Expect('1949 number 5', '[C19491231]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[1949年12月31日]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C24/12/31]');
        Observer.Expect('2024 number 1', '[C24/12/31]');
        Observer.Expect('2024 number 2', '[241231CD]');
        Observer.Expect('2024 number 3', '[C24/12/31]');
        Observer.Expect('2024 number 4', '[2024年12月C31日]');
        Observer.Expect('2024 number 5', '[C241231]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[2024年12月31日]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C2050/12/31]');
        Observer.Expect('2050 number 1', '[C2050/12/31]');
        Observer.Expect('2050 number 2', '[20501231CD]');
        Observer.Expect('2050 number 3', '[C2050/12/31]');
        Observer.Expect('2050 number 4', '[2050年12月C31日]');
        Observer.Expect('2050 number 5', '[C20501231]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[2050年12月31日]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[194]');
        Observer.Expect('1949-12-31 length 8', '[1949/12/]');
        Observer.Expect('1949-12-31 length 9', '[1949/12/3]');
        Observer.Expect('1949-12-31 length 10', '[1949/12/31]');
        Observer.Expect('1949-12-31 length 12', '[  1949/12/31]');
        Observer.Expect('1949-12-31 length -3', '[194]');
        Observer.Expect('1949-12-31 length -12', '[1949/12/31]');
        Observer.Expect('2000-03-05 length 3', '[00/]');
        Observer.Expect('2000-03-05 length 8', '[00/03/05]');
        Observer.Expect('2000-03-05 length 9', '[ 00/03/05]');
        Observer.Expect('2000-03-05 length 10', '[  00/03/05]');
        Observer.Expect('2000-03-05 length 12', '[    00/03/05]');
        Observer.Expect('2000-03-05 length -3', '[00/]');
        Observer.Expect('2000-03-05 length -12', '[00/03/05]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_jaJP_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, after CurrReport.FormatRegion := 'ja-JP'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 0, 'ja-JP');
        Observer.Expect('0005-03-05', '0005/03/05#');
        Observer.Expect('0999-03-05', '0999/03/05#');
        Observer.Expect('1000-03-05', '1000/03/05#');
        Observer.Expect('1753-03-05', '1753/03/05#1753/03/05 9:05:07');
        Observer.Expect('1899-12-31', '1899/12/31#1899/12/31 9:05:07');
        Observer.Expect('1900-03-05', '1900/03/05#1900/03/05 9:05:07');
        Observer.Expect('1949-12-31', '1949/12/31#1949/12/31 9:05:07');
        Observer.Expect('1950-01-01', '1950/01/01#1950/01/01 9:05:07');
        Observer.Expect('1999-12-31', '1999/12/31#1999/12/31 9:05:07');
        Observer.Expect('2000-03-05', '2000/03/05#2000/03/05 9:05:07');
        Observer.Expect('2049-12-31', '2049/12/31#2049/12/31 9:05:07');
        Observer.Expect('2050-01-01', '2050/01/01#2050/01/01 9:05:07');
        Observer.Expect('2100-03-05', '2100/03/05#2100/03/05 9:05:07');
        Observer.Expect('9999-03-05', '9999/03/05#9999/03/05 9:05:07');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_daDK_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, after CurrReport.FormatRegion := 'da-DK'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'da-DK', 'DateYears');
        Observer.Expect('0005-03-05', '05-03-0005 05-03-0005 05-03-0005');
        Observer.Expect('0999-03-05', '05-03-0999 05-03-0999 05-03-0999');
        Observer.Expect('1000-03-05', '05-03-1000 05-03-1000 05-03-1000');
        Observer.Expect('1753-03-05', '05-03-1753 05-03-1753 05-03-1753');
        Observer.Expect('1899-12-31', '31-12-1899 31-12-1899 31-12-1899');
        Observer.Expect('1900-03-05', '05-03-1900 05-03-1900 05-03-1900');
        Observer.Expect('1949-12-31', '31-12-1949 31-12-1949 31-12-1949');
        Observer.Expect('1950-01-01', '01-01-50 01-01-50 01-01-50');
        Observer.Expect('1999-12-31', '31-12-99 31-12-99 31-12-99');
        Observer.Expect('2000-03-05', '05-03-00 05-03-00 05-03-00');
        Observer.Expect('2049-12-31', '31-12-49 31-12-49 31-12-49');
        Observer.Expect('2050-01-01', '01-01-2050 01-01-2050 01-01-2050');
        Observer.Expect('2100-03-05', '05-03-2100 05-03-2100 05-03-2100');
        Observer.Expect('9999-03-05', '05-03-9999 05-03-9999 05-03-9999');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_daDK_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, after CurrReport.FormatRegion := 'da-DK'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'da-DK', 'DateTimeYears');
        Observer.Expect('1753-03-05', '05-03-1753 09:05');
        Observer.Expect('1899-12-31', '31-12-1899 09:05');
        Observer.Expect('1900-03-05', '05-03-1900 09:05');
        Observer.Expect('1949-12-31', '31-12-1949 09:05');
        Observer.Expect('1950-01-01', '01-01-50 09:05');
        Observer.Expect('1999-12-31', '31-12-99 09:05');
        Observer.Expect('2000-03-05', '05-03-00 09:05');
        Observer.Expect('2049-12-31', '31-12-49 09:05');
        Observer.Expect('2050-01-01', '01-01-2050 09:05');
        Observer.Expect('2100-03-05', '05-03-2100 09:05');
        Observer.Expect('9999-03-05', '05-03-9999 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_daDK_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'da-DK'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'da-DK', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31-12-1949]');
        Observer.Expect('1949 number 1', '[31-12-1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949-12-31]');
        Observer.Expect('1949 number 4', '[31. December 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31. Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05-03-24]');
        Observer.Expect('2024 number 1', '[05-03-24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24-03-05]');
        Observer.Expect('2024 number 4', '[5. March 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5. Mar 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01-01-2050]');
        Observer.Expect('2050 number 1', '[01-01-2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050-01-01]');
        Observer.Expect('2050 number 4', '[1. January 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1. Jan 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_daDK_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'da-DK'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'da-DK', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31-12-1949 23:59]');
        Observer.Expect('1949 number 1', '[31-12-1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31-12-1949 23:59]');
        Observer.Expect('1949 number 3', '[31-12-1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05-03-24 09:05]');
        Observer.Expect('2024 number 1', '[05-03-24 09:05:07]');
        Observer.Expect('2024 number 2', '[05-03-24 09:05]');
        Observer.Expect('2024 number 3', '[05-03-24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01-01-2050 00:00]');
        Observer.Expect('2050 number 1', '[01-01-2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01-01-2050 00:00]');
        Observer.Expect('2050 number 3', '[01-01-2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_daDK_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, after CurrReport.FormatRegion := 'da-DK'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'da-DK', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_daDK_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, after CurrReport.FormatRegion := 'da-DK'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'da-DK', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C31-12-1949]');
        Observer.Expect('1949 number 1', '[C31-12-1949]');
        Observer.Expect('1949 number 2', '[31121949CD]');
        Observer.Expect('1949 number 3', '[C1949-12-31]');
        Observer.Expect('1949 number 4', '[C31. December 1949]');
        Observer.Expect('1949 number 5', '[C31121949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[31. Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C31-12-24]');
        Observer.Expect('2024 number 1', '[C31-12-24]');
        Observer.Expect('2024 number 2', '[311224CD]');
        Observer.Expect('2024 number 3', '[C24-12-31]');
        Observer.Expect('2024 number 4', '[C31. December 2024]');
        Observer.Expect('2024 number 5', '[C311224]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[31. Dec 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C31-12-2050]');
        Observer.Expect('2050 number 1', '[C31-12-2050]');
        Observer.Expect('2050 number 2', '[31122050CD]');
        Observer.Expect('2050 number 3', '[C2050-12-31]');
        Observer.Expect('2050 number 4', '[C31. December 2050]');
        Observer.Expect('2050 number 5', '[C31122050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[31. Dec 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31-]');
        Observer.Expect('1949-12-31 length 8', '[31-12-19]');
        Observer.Expect('1949-12-31 length 9', '[31-12-194]');
        Observer.Expect('1949-12-31 length 10', '[31-12-1949]');
        Observer.Expect('1949-12-31 length 12', '[  31-12-1949]');
        Observer.Expect('1949-12-31 length -3', '[31-]');
        Observer.Expect('1949-12-31 length -12', '[31-12-1949]');
        Observer.Expect('2000-03-05 length 3', '[05-]');
        Observer.Expect('2000-03-05 length 8', '[05-03-00]');
        Observer.Expect('2000-03-05 length 9', '[ 05-03-00]');
        Observer.Expect('2000-03-05 length 10', '[  05-03-00]');
        Observer.Expect('2000-03-05 length 12', '[    05-03-00]');
        Observer.Expect('2000-03-05 length -3', '[05-]');
        Observer.Expect('2000-03-05 length -12', '[05-03-00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_daDK_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, after CurrReport.FormatRegion := 'da-DK'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 0, 'da-DK');
        Observer.Expect('0005-03-05', '05-03-0005#');
        Observer.Expect('0999-03-05', '05-03-0999#');
        Observer.Expect('1000-03-05', '05-03-1000#');
        Observer.Expect('1753-03-05', '05-03-1753#05-03-1753 09:05:07');
        Observer.Expect('1899-12-31', '31-12-1899#31-12-1899 09:05:07');
        Observer.Expect('1900-03-05', '05-03-1900#05-03-1900 09:05:07');
        Observer.Expect('1949-12-31', '31-12-1949#31-12-1949 09:05:07');
        Observer.Expect('1950-01-01', '01-01-1950#01-01-1950 09:05:07');
        Observer.Expect('1999-12-31', '31-12-1999#31-12-1999 09:05:07');
        Observer.Expect('2000-03-05', '05-03-2000#05-03-2000 09:05:07');
        Observer.Expect('2049-12-31', '31-12-2049#31-12-2049 09:05:07');
        Observer.Expect('2050-01-01', '01-01-2050#01-01-2050 09:05:07');
        Observer.Expect('2100-03-05', '05-03-2100#05-03-2100 09:05:07');
        Observer.Expect('9999-03-05', '05-03-9999#05-03-9999 09:05:07');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enUS_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, after CurrReport.FormatRegion := 'en-US'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-US', 'DateYears');
        Observer.Expect('0005-03-05', '03/05/0005 03/05/0005 03/05/0005');
        Observer.Expect('0999-03-05', '03/05/0999 03/05/0999 03/05/0999');
        Observer.Expect('1000-03-05', '03/05/1000 03/05/1000 03/05/1000');
        Observer.Expect('1753-03-05', '03/05/1753 03/05/1753 03/05/1753');
        Observer.Expect('1899-12-31', '12/31/1899 12/31/1899 12/31/1899');
        Observer.Expect('1900-03-05', '03/05/1900 03/05/1900 03/05/1900');
        Observer.Expect('1949-12-31', '12/31/1949 12/31/1949 12/31/1949');
        Observer.Expect('1950-01-01', '01/01/50 01/01/50 01/01/50');
        Observer.Expect('1999-12-31', '12/31/99 12/31/99 12/31/99');
        Observer.Expect('2000-03-05', '03/05/00 03/05/00 03/05/00');
        Observer.Expect('2049-12-31', '12/31/49 12/31/49 12/31/49');
        Observer.Expect('2050-01-01', '01/01/2050 01/01/2050 01/01/2050');
        Observer.Expect('2100-03-05', '03/05/2100 03/05/2100 03/05/2100');
        Observer.Expect('9999-03-05', '03/05/9999 03/05/9999 03/05/9999');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enUS_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, after CurrReport.FormatRegion := 'en-US'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-US', 'DateTimeYears');
        Observer.Expect('1753-03-05', '03/05/1753 09:05 AM');
        Observer.Expect('1899-12-31', '12/31/1899 09:05 AM');
        Observer.Expect('1900-03-05', '03/05/1900 09:05 AM');
        Observer.Expect('1949-12-31', '12/31/1949 09:05 AM');
        Observer.Expect('1950-01-01', '01/01/50 09:05 AM');
        Observer.Expect('1999-12-31', '12/31/99 09:05 AM');
        Observer.Expect('2000-03-05', '03/05/00 09:05 AM');
        Observer.Expect('2049-12-31', '12/31/49 09:05 AM');
        Observer.Expect('2050-01-01', '01/01/2050 09:05 AM');
        Observer.Expect('2100-03-05', '03/05/2100 09:05 AM');
        Observer.Expect('9999-03-05', '03/05/9999 09:05 AM');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enUS_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'en-US'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-US', 'DateNumbers');
        Observer.Expect('1949 number 0', '[12/31/1949]');
        Observer.Expect('1949 number 1', '[12/31/1949]');
        Observer.Expect('1949 number 2', '[12311949D]');
        Observer.Expect('1949 number 3', '[1949/12/31]');
        Observer.Expect('1949 number 4', '[December 31, 1949]');
        Observer.Expect('1949 number 5', '[12311949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[Dec 31, 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[03/05/24]');
        Observer.Expect('2024 number 1', '[03/05/24]');
        Observer.Expect('2024 number 2', '[030524D]');
        Observer.Expect('2024 number 3', '[24/03/05]');
        Observer.Expect('2024 number 4', '[March 5, 2024]');
        Observer.Expect('2024 number 5', '[030524]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[Mar 5, 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01/01/2050]');
        Observer.Expect('2050 number 1', '[01/01/2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050/01/01]');
        Observer.Expect('2050 number 4', '[January 1, 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[Jan 1, 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enUS_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'en-US'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-US', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[12/31/1949 11:59 PM]');
        Observer.Expect('1949 number 1', '[12/31/1949 11:59:59.123 PM]');
        Observer.Expect('1949 number 2', '[12/31/1949 11:59 PM]');
        Observer.Expect('1949 number 3', '[12/31/1949 11:59:59 PM]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[03/05/24 09:05 AM]');
        Observer.Expect('2024 number 1', '[03/05/24 09:05:07 AM]');
        Observer.Expect('2024 number 2', '[03/05/24 09:05 AM]');
        Observer.Expect('2024 number 3', '[03/05/24 09:05:07 AM]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01/01/2050 12:00 AM]');
        Observer.Expect('2050 number 1', '[01/01/2050 12:00:00 AM]');
        Observer.Expect('2050 number 2', '[01/01/2050 12:00 AM]');
        Observer.Expect('2050 number 3', '[01/01/2050 12:00:00 AM]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enUS_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, after CurrReport.FormatRegion := 'en-US'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-US', 'TimeNumbers');
        Observer.Expect('morning number 0', '[ 9:05:07 AM]');
        Observer.Expect('morning number 1', '[ 9:05:07 AM]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[ 2:30:15 PM]');
        Observer.Expect('afternoon number 1', '[ 2:30:15.123 PM]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[12:00:00 AM]');
        Observer.Expect('midnight number 1', '[12:00:00 AM]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enUS_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, after CurrReport.FormatRegion := 'en-US'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-US', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C12/31/1949]');
        Observer.Expect('1949 number 1', '[C12/31/1949]');
        Observer.Expect('1949 number 2', '[12311949CD]');
        Observer.Expect('1949 number 3', '[C1949/12/31]');
        Observer.Expect('1949 number 4', '[December C31, 1949]');
        Observer.Expect('1949 number 5', '[C12311949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[Dec 31, 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C12/31/24]');
        Observer.Expect('2024 number 1', '[C12/31/24]');
        Observer.Expect('2024 number 2', '[123124CD]');
        Observer.Expect('2024 number 3', '[C24/12/31]');
        Observer.Expect('2024 number 4', '[December C31, 2024]');
        Observer.Expect('2024 number 5', '[C123124]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[Dec 31, 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C12/31/2050]');
        Observer.Expect('2050 number 1', '[C12/31/2050]');
        Observer.Expect('2050 number 2', '[12312050CD]');
        Observer.Expect('2050 number 3', '[C2050/12/31]');
        Observer.Expect('2050 number 4', '[December C31, 2050]');
        Observer.Expect('2050 number 5', '[C12312050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[Dec 31, 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[12/]');
        Observer.Expect('1949-12-31 length 8', '[12/31/19]');
        Observer.Expect('1949-12-31 length 9', '[12/31/194]');
        Observer.Expect('1949-12-31 length 10', '[12/31/1949]');
        Observer.Expect('1949-12-31 length 12', '[  12/31/1949]');
        Observer.Expect('1949-12-31 length -3', '[12/]');
        Observer.Expect('1949-12-31 length -12', '[12/31/1949]');
        Observer.Expect('2000-03-05 length 3', '[03/]');
        Observer.Expect('2000-03-05 length 8', '[03/05/00]');
        Observer.Expect('2000-03-05 length 9', '[ 03/05/00]');
        Observer.Expect('2000-03-05 length 10', '[  03/05/00]');
        Observer.Expect('2000-03-05 length 12', '[    03/05/00]');
        Observer.Expect('2000-03-05 length -3', '[03/]');
        Observer.Expect('2000-03-05 length -12', '[03/05/00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enUS_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, after CurrReport.FormatRegion := 'en-US'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 0, 'en-US');
        Observer.Expect('0005-03-05', '3/5/0005#');
        Observer.Expect('0999-03-05', '3/5/0999#');
        Observer.Expect('1000-03-05', '3/5/1000#');
        Observer.Expect('1753-03-05', '3/5/1753#3/5/1753 9:05:07 AM');
        Observer.Expect('1899-12-31', '12/31/1899#12/31/1899 9:05:07 AM');
        Observer.Expect('1900-03-05', '3/5/1900#3/5/1900 9:05:07 AM');
        Observer.Expect('1949-12-31', '12/31/1949#12/31/1949 9:05:07 AM');
        Observer.Expect('1950-01-01', '1/1/1950#1/1/1950 9:05:07 AM');
        Observer.Expect('1999-12-31', '12/31/1999#12/31/1999 9:05:07 AM');
        Observer.Expect('2000-03-05', '3/5/2000#3/5/2000 9:05:07 AM');
        Observer.Expect('2049-12-31', '12/31/2049#12/31/2049 9:05:07 AM');
        Observer.Expect('2050-01-01', '1/1/2050#1/1/2050 9:05:07 AM');
        Observer.Expect('2100-03-05', '3/5/2100#3/5/2100 9:05:07 AM');
        Observer.Expect('9999-03-05', '3/5/9999#3/5/9999 9:05:07 AM');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlNL_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, after CurrReport.FormatRegion := 'nl-NL'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nl-NL', 'DateYears');
        Observer.Expect('0005-03-05', '05-03-0005 05-03-0005 05-03-0005');
        Observer.Expect('0999-03-05', '05-03-0999 05-03-0999 05-03-0999');
        Observer.Expect('1000-03-05', '05-03-1000 05-03-1000 05-03-1000');
        Observer.Expect('1753-03-05', '05-03-1753 05-03-1753 05-03-1753');
        Observer.Expect('1899-12-31', '31-12-1899 31-12-1899 31-12-1899');
        Observer.Expect('1900-03-05', '05-03-1900 05-03-1900 05-03-1900');
        Observer.Expect('1949-12-31', '31-12-1949 31-12-1949 31-12-1949');
        Observer.Expect('1950-01-01', '01-01-50 01-01-50 01-01-50');
        Observer.Expect('1999-12-31', '31-12-99 31-12-99 31-12-99');
        Observer.Expect('2000-03-05', '05-03-00 05-03-00 05-03-00');
        Observer.Expect('2049-12-31', '31-12-49 31-12-49 31-12-49');
        Observer.Expect('2050-01-01', '01-01-2050 01-01-2050 01-01-2050');
        Observer.Expect('2100-03-05', '05-03-2100 05-03-2100 05-03-2100');
        Observer.Expect('9999-03-05', '05-03-9999 05-03-9999 05-03-9999');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlNL_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, after CurrReport.FormatRegion := 'nl-NL'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nl-NL', 'DateTimeYears');
        Observer.Expect('1753-03-05', '05-03-1753 09:05');
        Observer.Expect('1899-12-31', '31-12-1899 09:05');
        Observer.Expect('1900-03-05', '05-03-1900 09:05');
        Observer.Expect('1949-12-31', '31-12-1949 09:05');
        Observer.Expect('1950-01-01', '01-01-50 09:05');
        Observer.Expect('1999-12-31', '31-12-99 09:05');
        Observer.Expect('2000-03-05', '05-03-00 09:05');
        Observer.Expect('2049-12-31', '31-12-49 09:05');
        Observer.Expect('2050-01-01', '01-01-2050 09:05');
        Observer.Expect('2100-03-05', '05-03-2100 09:05');
        Observer.Expect('9999-03-05', '05-03-9999 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlNL_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'nl-NL'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nl-NL', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31-12-1949]');
        Observer.Expect('1949 number 1', '[31-12-1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949-12-31]');
        Observer.Expect('1949 number 4', '[31 December 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31 Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05-03-24]');
        Observer.Expect('2024 number 1', '[05-03-24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24-03-05]');
        Observer.Expect('2024 number 4', '[5 March 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5 Mar 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01-01-2050]');
        Observer.Expect('2050 number 1', '[01-01-2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050-01-01]');
        Observer.Expect('2050 number 4', '[1 January 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1 Jan 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlNL_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'nl-NL'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nl-NL', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31-12-1949 23:59]');
        Observer.Expect('1949 number 1', '[31-12-1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31-12-1949 23:59]');
        Observer.Expect('1949 number 3', '[31-12-1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05-03-24 09:05]');
        Observer.Expect('2024 number 1', '[05-03-24 09:05:07]');
        Observer.Expect('2024 number 2', '[05-03-24 09:05]');
        Observer.Expect('2024 number 3', '[05-03-24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01-01-2050 00:00]');
        Observer.Expect('2050 number 1', '[01-01-2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01-01-2050 00:00]');
        Observer.Expect('2050 number 3', '[01-01-2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlNL_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, after CurrReport.FormatRegion := 'nl-NL'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nl-NL', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlNL_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, after CurrReport.FormatRegion := 'nl-NL'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nl-NL', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C31-12-1949]');
        Observer.Expect('1949 number 1', '[C31-12-1949]');
        Observer.Expect('1949 number 2', '[31121949CD]');
        Observer.Expect('1949 number 3', '[C1949-12-31]');
        Observer.Expect('1949 number 4', '[C31 December 1949]');
        Observer.Expect('1949 number 5', '[C31121949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[31 Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C31-12-24]');
        Observer.Expect('2024 number 1', '[C31-12-24]');
        Observer.Expect('2024 number 2', '[311224CD]');
        Observer.Expect('2024 number 3', '[C24-12-31]');
        Observer.Expect('2024 number 4', '[C31 December 2024]');
        Observer.Expect('2024 number 5', '[C311224]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[31 Dec 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C31-12-2050]');
        Observer.Expect('2050 number 1', '[C31-12-2050]');
        Observer.Expect('2050 number 2', '[31122050CD]');
        Observer.Expect('2050 number 3', '[C2050-12-31]');
        Observer.Expect('2050 number 4', '[C31 December 2050]');
        Observer.Expect('2050 number 5', '[C31122050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[31 Dec 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31-]');
        Observer.Expect('1949-12-31 length 8', '[31-12-19]');
        Observer.Expect('1949-12-31 length 9', '[31-12-194]');
        Observer.Expect('1949-12-31 length 10', '[31-12-1949]');
        Observer.Expect('1949-12-31 length 12', '[  31-12-1949]');
        Observer.Expect('1949-12-31 length -3', '[31-]');
        Observer.Expect('1949-12-31 length -12', '[31-12-1949]');
        Observer.Expect('2000-03-05 length 3', '[05-]');
        Observer.Expect('2000-03-05 length 8', '[05-03-00]');
        Observer.Expect('2000-03-05 length 9', '[ 05-03-00]');
        Observer.Expect('2000-03-05 length 10', '[  05-03-00]');
        Observer.Expect('2000-03-05 length 12', '[    05-03-00]');
        Observer.Expect('2000-03-05 length -3', '[05-]');
        Observer.Expect('2000-03-05 length -12', '[05-03-00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlNL_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, after CurrReport.FormatRegion := 'nl-NL'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 0, 'nl-NL');
        Observer.Expect('0005-03-05', '5-3-0005#');
        Observer.Expect('0999-03-05', '5-3-0999#');
        Observer.Expect('1000-03-05', '5-3-1000#');
        Observer.Expect('1753-03-05', '5-3-1753#5-3-1753 09:05:07');
        Observer.Expect('1899-12-31', '31-12-1899#31-12-1899 09:05:07');
        Observer.Expect('1900-03-05', '5-3-1900#5-3-1900 09:05:07');
        Observer.Expect('1949-12-31', '31-12-1949#31-12-1949 09:05:07');
        Observer.Expect('1950-01-01', '1-1-1950#1-1-1950 09:05:07');
        Observer.Expect('1999-12-31', '31-12-1999#31-12-1999 09:05:07');
        Observer.Expect('2000-03-05', '5-3-2000#5-3-2000 09:05:07');
        Observer.Expect('2049-12-31', '31-12-2049#31-12-2049 09:05:07');
        Observer.Expect('2050-01-01', '1-1-2050#1-1-2050 09:05:07');
        Observer.Expect('2100-03-05', '5-3-2100#5-3-2100 09:05:07');
        Observer.Expect('9999-03-05', '5-3-9999#5-3-9999 09:05:07');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deCH_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, after CurrReport.FormatRegion := 'de-CH'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-CH', 'DateYears');
        Observer.Expect('0005-03-05', '05.03.0005 05.03.0005 05.03.0005');
        Observer.Expect('0999-03-05', '05.03.0999 05.03.0999 05.03.0999');
        Observer.Expect('1000-03-05', '05.03.1000 05.03.1000 05.03.1000');
        Observer.Expect('1753-03-05', '05.03.1753 05.03.1753 05.03.1753');
        Observer.Expect('1899-12-31', '31.12.1899 31.12.1899 31.12.1899');
        Observer.Expect('1900-03-05', '05.03.1900 05.03.1900 05.03.1900');
        Observer.Expect('1949-12-31', '31.12.1949 31.12.1949 31.12.1949');
        Observer.Expect('1950-01-01', '01.01.50 01.01.50 01.01.50');
        Observer.Expect('1999-12-31', '31.12.99 31.12.99 31.12.99');
        Observer.Expect('2000-03-05', '05.03.00 05.03.00 05.03.00');
        Observer.Expect('2049-12-31', '31.12.49 31.12.49 31.12.49');
        Observer.Expect('2050-01-01', '01.01.2050 01.01.2050 01.01.2050');
        Observer.Expect('2100-03-05', '05.03.2100 05.03.2100 05.03.2100');
        Observer.Expect('9999-03-05', '05.03.9999 05.03.9999 05.03.9999');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deCH_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, after CurrReport.FormatRegion := 'de-CH'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-CH', 'DateTimeYears');
        Observer.Expect('1753-03-05', '05.03.1753 09:05');
        Observer.Expect('1899-12-31', '31.12.1899 09:05');
        Observer.Expect('1900-03-05', '05.03.1900 09:05');
        Observer.Expect('1949-12-31', '31.12.1949 09:05');
        Observer.Expect('1950-01-01', '01.01.50 09:05');
        Observer.Expect('1999-12-31', '31.12.99 09:05');
        Observer.Expect('2000-03-05', '05.03.00 09:05');
        Observer.Expect('2049-12-31', '31.12.49 09:05');
        Observer.Expect('2050-01-01', '01.01.2050 09:05');
        Observer.Expect('2100-03-05', '05.03.2100 09:05');
        Observer.Expect('9999-03-05', '05.03.9999 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deCH_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'de-CH'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-CH', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31.12.1949]');
        Observer.Expect('1949 number 1', '[31.12.1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949.12.31]');
        Observer.Expect('1949 number 4', '[31. December 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31. Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05.03.24]');
        Observer.Expect('2024 number 1', '[05.03.24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24.03.05]');
        Observer.Expect('2024 number 4', '[5. March 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5. Mar 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01.01.2050]');
        Observer.Expect('2050 number 1', '[01.01.2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050.01.01]');
        Observer.Expect('2050 number 4', '[1. January 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1. Jan 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deCH_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'de-CH'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-CH', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31.12.1949 23:59]');
        Observer.Expect('1949 number 1', '[31.12.1949 23:59:59.123]');
        Observer.Expect('1949 number 2', '[31.12.1949 23:59]');
        Observer.Expect('1949 number 3', '[31.12.1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05.03.24 09:05]');
        Observer.Expect('2024 number 1', '[05.03.24 09:05:07]');
        Observer.Expect('2024 number 2', '[05.03.24 09:05]');
        Observer.Expect('2024 number 3', '[05.03.24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01.01.2050 00:00]');
        Observer.Expect('2050 number 1', '[01.01.2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01.01.2050 00:00]');
        Observer.Expect('2050 number 3', '[01.01.2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deCH_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, after CurrReport.FormatRegion := 'de-CH'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-CH', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15.123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deCH_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, after CurrReport.FormatRegion := 'de-CH'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-CH', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C31.12.1949]');
        Observer.Expect('1949 number 1', '[C31.12.1949]');
        Observer.Expect('1949 number 2', '[31121949CD]');
        Observer.Expect('1949 number 3', '[C1949.12.31]');
        Observer.Expect('1949 number 4', '[C31. December 1949]');
        Observer.Expect('1949 number 5', '[C31121949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[31. Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C31.12.24]');
        Observer.Expect('2024 number 1', '[C31.12.24]');
        Observer.Expect('2024 number 2', '[311224CD]');
        Observer.Expect('2024 number 3', '[C24.12.31]');
        Observer.Expect('2024 number 4', '[C31. December 2024]');
        Observer.Expect('2024 number 5', '[C311224]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[31. Dec 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C31.12.2050]');
        Observer.Expect('2050 number 1', '[C31.12.2050]');
        Observer.Expect('2050 number 2', '[31122050CD]');
        Observer.Expect('2050 number 3', '[C2050.12.31]');
        Observer.Expect('2050 number 4', '[C31. December 2050]');
        Observer.Expect('2050 number 5', '[C31122050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[31. Dec 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31.]');
        Observer.Expect('1949-12-31 length 8', '[31.12.19]');
        Observer.Expect('1949-12-31 length 9', '[31.12.194]');
        Observer.Expect('1949-12-31 length 10', '[31.12.1949]');
        Observer.Expect('1949-12-31 length 12', '[  31.12.1949]');
        Observer.Expect('1949-12-31 length -3', '[31.]');
        Observer.Expect('1949-12-31 length -12', '[31.12.1949]');
        Observer.Expect('2000-03-05 length 3', '[05.]');
        Observer.Expect('2000-03-05 length 8', '[05.03.00]');
        Observer.Expect('2000-03-05 length 9', '[ 05.03.00]');
        Observer.Expect('2000-03-05 length 10', '[  05.03.00]');
        Observer.Expect('2000-03-05 length 12', '[    05.03.00]');
        Observer.Expect('2000-03-05 length -3', '[05.]');
        Observer.Expect('2000-03-05 length -12', '[05.03.00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deCH_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, after CurrReport.FormatRegion := 'de-CH'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 0, 'de-CH');
        Observer.Expect('0005-03-05', '05.03.0005#');
        Observer.Expect('0999-03-05', '05.03.0999#');
        Observer.Expect('1000-03-05', '05.03.1000#');
        Observer.Expect('1753-03-05', '05.03.1753#05.03.1753 09:05:07');
        Observer.Expect('1899-12-31', '31.12.1899#31.12.1899 09:05:07');
        Observer.Expect('1900-03-05', '05.03.1900#05.03.1900 09:05:07');
        Observer.Expect('1949-12-31', '31.12.1949#31.12.1949 09:05:07');
        Observer.Expect('1950-01-01', '01.01.1950#01.01.1950 09:05:07');
        Observer.Expect('1999-12-31', '31.12.1999#31.12.1999 09:05:07');
        Observer.Expect('2000-03-05', '05.03.2000#05.03.2000 09:05:07');
        Observer.Expect('2049-12-31', '31.12.2049#31.12.2049 09:05:07');
        Observer.Expect('2050-01-01', '01.01.2050#01.01.2050 09:05:07');
        Observer.Expect('2100-03-05', '05.03.2100#05.03.2100 09:05:07');
        Observer.Expect('9999-03-05', '05.03.9999#05.03.9999 09:05:07');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_itIT_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, after CurrReport.FormatRegion := 'it-IT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'it-IT', 'DateYears');
        Observer.Expect('0005-03-05', '05/03/0005 05/03/0005 05/03/0005');
        Observer.Expect('0999-03-05', '05/03/0999 05/03/0999 05/03/0999');
        Observer.Expect('1000-03-05', '05/03/1000 05/03/1000 05/03/1000');
        Observer.Expect('1753-03-05', '05/03/1753 05/03/1753 05/03/1753');
        Observer.Expect('1899-12-31', '31/12/1899 31/12/1899 31/12/1899');
        Observer.Expect('1900-03-05', '05/03/1900 05/03/1900 05/03/1900');
        Observer.Expect('1949-12-31', '31/12/1949 31/12/1949 31/12/1949');
        Observer.Expect('1950-01-01', '01/01/50 01/01/50 01/01/50');
        Observer.Expect('1999-12-31', '31/12/99 31/12/99 31/12/99');
        Observer.Expect('2000-03-05', '05/03/00 05/03/00 05/03/00');
        Observer.Expect('2049-12-31', '31/12/49 31/12/49 31/12/49');
        Observer.Expect('2050-01-01', '01/01/2050 01/01/2050 01/01/2050');
        Observer.Expect('2100-03-05', '05/03/2100 05/03/2100 05/03/2100');
        Observer.Expect('9999-03-05', '05/03/9999 05/03/9999 05/03/9999');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_itIT_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, after CurrReport.FormatRegion := 'it-IT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'it-IT', 'DateTimeYears');
        Observer.Expect('1753-03-05', '05/03/1753 09:05');
        Observer.Expect('1899-12-31', '31/12/1899 09:05');
        Observer.Expect('1900-03-05', '05/03/1900 09:05');
        Observer.Expect('1949-12-31', '31/12/1949 09:05');
        Observer.Expect('1950-01-01', '01/01/50 09:05');
        Observer.Expect('1999-12-31', '31/12/99 09:05');
        Observer.Expect('2000-03-05', '05/03/00 09:05');
        Observer.Expect('2049-12-31', '31/12/49 09:05');
        Observer.Expect('2050-01-01', '01/01/2050 09:05');
        Observer.Expect('2100-03-05', '05/03/2100 09:05');
        Observer.Expect('9999-03-05', '05/03/9999 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_itIT_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'it-IT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'it-IT', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949]');
        Observer.Expect('1949 number 1', '[31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949/12/31]');
        Observer.Expect('1949 number 4', '[31 December 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31 Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05/03/24]');
        Observer.Expect('2024 number 1', '[05/03/24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24/03/05]');
        Observer.Expect('2024 number 4', '[5 March 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5 Mar 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01/01/2050]');
        Observer.Expect('2050 number 1', '[01/01/2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050/01/01]');
        Observer.Expect('2050 number 4', '[1 January 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1 Jan 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_itIT_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'it-IT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'it-IT', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 1', '[31/12/1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 3', '[31/12/1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05/03/24 09:05]');
        Observer.Expect('2024 number 1', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 2', '[05/03/24 09:05]');
        Observer.Expect('2024 number 3', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 1', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 3', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_itIT_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, after CurrReport.FormatRegion := 'it-IT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'it-IT', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_itIT_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, after CurrReport.FormatRegion := 'it-IT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'it-IT', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C31/12/1949]');
        Observer.Expect('1949 number 1', '[C31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949CD]');
        Observer.Expect('1949 number 3', '[C1949/12/31]');
        Observer.Expect('1949 number 4', '[C31 December 1949]');
        Observer.Expect('1949 number 5', '[C31121949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[31 Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C31/12/24]');
        Observer.Expect('2024 number 1', '[C31/12/24]');
        Observer.Expect('2024 number 2', '[311224CD]');
        Observer.Expect('2024 number 3', '[C24/12/31]');
        Observer.Expect('2024 number 4', '[C31 December 2024]');
        Observer.Expect('2024 number 5', '[C311224]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[31 Dec 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C31/12/2050]');
        Observer.Expect('2050 number 1', '[C31/12/2050]');
        Observer.Expect('2050 number 2', '[31122050CD]');
        Observer.Expect('2050 number 3', '[C2050/12/31]');
        Observer.Expect('2050 number 4', '[C31 December 2050]');
        Observer.Expect('2050 number 5', '[C31122050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[31 Dec 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31/]');
        Observer.Expect('1949-12-31 length 8', '[31/12/19]');
        Observer.Expect('1949-12-31 length 9', '[31/12/194]');
        Observer.Expect('1949-12-31 length 10', '[31/12/1949]');
        Observer.Expect('1949-12-31 length 12', '[  31/12/1949]');
        Observer.Expect('1949-12-31 length -3', '[31/]');
        Observer.Expect('1949-12-31 length -12', '[31/12/1949]');
        Observer.Expect('2000-03-05 length 3', '[05/]');
        Observer.Expect('2000-03-05 length 8', '[05/03/00]');
        Observer.Expect('2000-03-05 length 9', '[ 05/03/00]');
        Observer.Expect('2000-03-05 length 10', '[  05/03/00]');
        Observer.Expect('2000-03-05 length 12', '[    05/03/00]');
        Observer.Expect('2000-03-05 length -3', '[05/]');
        Observer.Expect('2000-03-05 length -12', '[05/03/00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_itIT_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, after CurrReport.FormatRegion := 'it-IT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 0, 'it-IT');
        Observer.Expect('0005-03-05', '05/03/0005#');
        Observer.Expect('0999-03-05', '05/03/0999#');
        Observer.Expect('1000-03-05', '05/03/1000#');
        Observer.Expect('1753-03-05', '05/03/1753#05/03/1753 09:05:07');
        Observer.Expect('1899-12-31', '31/12/1899#31/12/1899 09:05:07');
        Observer.Expect('1900-03-05', '05/03/1900#05/03/1900 09:05:07');
        Observer.Expect('1949-12-31', '31/12/1949#31/12/1949 09:05:07');
        Observer.Expect('1950-01-01', '01/01/1950#01/01/1950 09:05:07');
        Observer.Expect('1999-12-31', '31/12/1999#31/12/1999 09:05:07');
        Observer.Expect('2000-03-05', '05/03/2000#05/03/2000 09:05:07');
        Observer.Expect('2049-12-31', '31/12/2049#31/12/2049 09:05:07');
        Observer.Expect('2050-01-01', '01/01/2050#01/01/2050 09:05:07');
        Observer.Expect('2100-03-05', '05/03/2100#05/03/2100 09:05:07');
        Observer.Expect('9999-03-05', '05/03/9999#05/03/9999 09:05:07');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esES_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, after CurrReport.FormatRegion := 'es-ES'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'es-ES', 'DateYears');
        Observer.Expect('0005-03-05', '05/03/0005 05/03/0005 05/03/0005');
        Observer.Expect('0999-03-05', '05/03/0999 05/03/0999 05/03/0999');
        Observer.Expect('1000-03-05', '05/03/1000 05/03/1000 05/03/1000');
        Observer.Expect('1753-03-05', '05/03/1753 05/03/1753 05/03/1753');
        Observer.Expect('1899-12-31', '31/12/1899 31/12/1899 31/12/1899');
        Observer.Expect('1900-03-05', '05/03/1900 05/03/1900 05/03/1900');
        Observer.Expect('1949-12-31', '31/12/1949 31/12/1949 31/12/1949');
        Observer.Expect('1950-01-01', '01/01/50 01/01/50 01/01/50');
        Observer.Expect('1999-12-31', '31/12/99 31/12/99 31/12/99');
        Observer.Expect('2000-03-05', '05/03/00 05/03/00 05/03/00');
        Observer.Expect('2049-12-31', '31/12/49 31/12/49 31/12/49');
        Observer.Expect('2050-01-01', '01/01/2050 01/01/2050 01/01/2050');
        Observer.Expect('2100-03-05', '05/03/2100 05/03/2100 05/03/2100');
        Observer.Expect('9999-03-05', '05/03/9999 05/03/9999 05/03/9999');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esES_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, after CurrReport.FormatRegion := 'es-ES'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'es-ES', 'DateTimeYears');
        Observer.Expect('1753-03-05', '05/03/1753 09:05');
        Observer.Expect('1899-12-31', '31/12/1899 09:05');
        Observer.Expect('1900-03-05', '05/03/1900 09:05');
        Observer.Expect('1949-12-31', '31/12/1949 09:05');
        Observer.Expect('1950-01-01', '01/01/50 09:05');
        Observer.Expect('1999-12-31', '31/12/99 09:05');
        Observer.Expect('2000-03-05', '05/03/00 09:05');
        Observer.Expect('2049-12-31', '31/12/49 09:05');
        Observer.Expect('2050-01-01', '01/01/2050 09:05');
        Observer.Expect('2100-03-05', '05/03/2100 09:05');
        Observer.Expect('9999-03-05', '05/03/9999 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esES_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'es-ES'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'es-ES', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949]');
        Observer.Expect('1949 number 1', '[31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949/12/31]');
        Observer.Expect('1949 number 4', '[31 de December de 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31 de Dec de 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05/03/24]');
        Observer.Expect('2024 number 1', '[05/03/24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24/03/05]');
        Observer.Expect('2024 number 4', '[5 de March de 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5 de Mar de 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01/01/2050]');
        Observer.Expect('2050 number 1', '[01/01/2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050/01/01]');
        Observer.Expect('2050 number 4', '[1 de January de 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1 de Jan de 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esES_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'es-ES'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'es-ES', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 1', '[31/12/1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 3', '[31/12/1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05/03/24 09:05]');
        Observer.Expect('2024 number 1', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 2', '[05/03/24 09:05]');
        Observer.Expect('2024 number 3', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 1', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 3', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esES_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, after CurrReport.FormatRegion := 'es-ES'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'es-ES', 'TimeNumbers');
        Observer.Expect('morning number 0', '[ 9:05:07]');
        Observer.Expect('morning number 1', '[ 9:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[ 0:00:00]');
        Observer.Expect('midnight number 1', '[ 0:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esES_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, after CurrReport.FormatRegion := 'es-ES'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'es-ES', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C31/12/1949]');
        Observer.Expect('1949 number 1', '[C31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949CD]');
        Observer.Expect('1949 number 3', '[C1949/12/31]');
        Observer.Expect('1949 number 4', '[C31 de December de 1949]');
        Observer.Expect('1949 number 5', '[C31121949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[31 de Dec de 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C31/12/24]');
        Observer.Expect('2024 number 1', '[C31/12/24]');
        Observer.Expect('2024 number 2', '[311224CD]');
        Observer.Expect('2024 number 3', '[C24/12/31]');
        Observer.Expect('2024 number 4', '[C31 de December de 2024]');
        Observer.Expect('2024 number 5', '[C311224]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[31 de Dec de 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C31/12/2050]');
        Observer.Expect('2050 number 1', '[C31/12/2050]');
        Observer.Expect('2050 number 2', '[31122050CD]');
        Observer.Expect('2050 number 3', '[C2050/12/31]');
        Observer.Expect('2050 number 4', '[C31 de December de 2050]');
        Observer.Expect('2050 number 5', '[C31122050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[31 de Dec de 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31/]');
        Observer.Expect('1949-12-31 length 8', '[31/12/19]');
        Observer.Expect('1949-12-31 length 9', '[31/12/194]');
        Observer.Expect('1949-12-31 length 10', '[31/12/1949]');
        Observer.Expect('1949-12-31 length 12', '[  31/12/1949]');
        Observer.Expect('1949-12-31 length -3', '[31/]');
        Observer.Expect('1949-12-31 length -12', '[31/12/1949]');
        Observer.Expect('2000-03-05 length 3', '[05/]');
        Observer.Expect('2000-03-05 length 8', '[05/03/00]');
        Observer.Expect('2000-03-05 length 9', '[ 05/03/00]');
        Observer.Expect('2000-03-05 length 10', '[  05/03/00]');
        Observer.Expect('2000-03-05 length 12', '[    05/03/00]');
        Observer.Expect('2000-03-05 length -3', '[05/]');
        Observer.Expect('2000-03-05 length -12', '[05/03/00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esES_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, after CurrReport.FormatRegion := 'es-ES'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 0, 'es-ES');
        Observer.Expect('0005-03-05', '05/03/0005#');
        Observer.Expect('0999-03-05', '05/03/0999#');
        Observer.Expect('1000-03-05', '05/03/1000#');
        Observer.Expect('1753-03-05', '05/03/1753#05/03/1753 9:05:07');
        Observer.Expect('1899-12-31', '31/12/1899#31/12/1899 9:05:07');
        Observer.Expect('1900-03-05', '05/03/1900#05/03/1900 9:05:07');
        Observer.Expect('1949-12-31', '31/12/1949#31/12/1949 9:05:07');
        Observer.Expect('1950-01-01', '01/01/1950#01/01/1950 9:05:07');
        Observer.Expect('1999-12-31', '31/12/1999#31/12/1999 9:05:07');
        Observer.Expect('2000-03-05', '05/03/2000#05/03/2000 9:05:07');
        Observer.Expect('2049-12-31', '31/12/2049#31/12/2049 9:05:07');
        Observer.Expect('2050-01-01', '01/01/2050#01/01/2050 9:05:07');
        Observer.Expect('2100-03-05', '05/03/2100#05/03/2100 9:05:07');
        Observer.Expect('9999-03-05', '05/03/9999#05/03/9999 9:05:07');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_svSE_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, after CurrReport.FormatRegion := 'sv-SE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'sv-SE', 'DateYears');
        Observer.Expect('0005-03-05', '0005-03-05 0005-03-05 0005-03-05');
        Observer.Expect('0999-03-05', '0999-03-05 0999-03-05 0999-03-05');
        Observer.Expect('1000-03-05', '1000-03-05 1000-03-05 1000-03-05');
        Observer.Expect('1753-03-05', '1753-03-05 1753-03-05 1753-03-05');
        Observer.Expect('1899-12-31', '1899-12-31 1899-12-31 1899-12-31');
        Observer.Expect('1900-03-05', '1900-03-05 1900-03-05 1900-03-05');
        Observer.Expect('1949-12-31', '1949-12-31 1949-12-31 1949-12-31');
        Observer.Expect('1950-01-01', '50-01-01 50-01-01 50-01-01');
        Observer.Expect('1999-12-31', '99-12-31 99-12-31 99-12-31');
        Observer.Expect('2000-03-05', '00-03-05 00-03-05 00-03-05');
        Observer.Expect('2049-12-31', '49-12-31 49-12-31 49-12-31');
        Observer.Expect('2050-01-01', '2050-01-01 2050-01-01 2050-01-01');
        Observer.Expect('2100-03-05', '2100-03-05 2100-03-05 2100-03-05');
        Observer.Expect('9999-03-05', '9999-03-05 9999-03-05 9999-03-05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_svSE_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, after CurrReport.FormatRegion := 'sv-SE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'sv-SE', 'DateTimeYears');
        Observer.Expect('1753-03-05', '1753-03-05 09:05');
        Observer.Expect('1899-12-31', '1899-12-31 09:05');
        Observer.Expect('1900-03-05', '1900-03-05 09:05');
        Observer.Expect('1949-12-31', '1949-12-31 09:05');
        Observer.Expect('1950-01-01', '50-01-01 09:05');
        Observer.Expect('1999-12-31', '99-12-31 09:05');
        Observer.Expect('2000-03-05', '00-03-05 09:05');
        Observer.Expect('2049-12-31', '49-12-31 09:05');
        Observer.Expect('2050-01-01', '2050-01-01 09:05');
        Observer.Expect('2100-03-05', '2100-03-05 09:05');
        Observer.Expect('9999-03-05', '9999-03-05 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_svSE_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'sv-SE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'sv-SE', 'DateNumbers');
        Observer.Expect('1949 number 0', '[1949-12-31]');
        Observer.Expect('1949 number 1', '[1949-12-31]');
        Observer.Expect('1949 number 2', '[19491231D]');
        Observer.Expect('1949 number 3', '[1949-12-31]');
        Observer.Expect('1949 number 4', '[den 31 December 1949]');
        Observer.Expect('1949 number 5', '[19491231]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[den 31 Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[24-03-05]');
        Observer.Expect('2024 number 1', '[24-03-05]');
        Observer.Expect('2024 number 2', '[240305D]');
        Observer.Expect('2024 number 3', '[24-03-05]');
        Observer.Expect('2024 number 4', '[den 5 March 2024]');
        Observer.Expect('2024 number 5', '[240305]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[den 5 Mar 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[2050-01-01]');
        Observer.Expect('2050 number 1', '[2050-01-01]');
        Observer.Expect('2050 number 2', '[20500101D]');
        Observer.Expect('2050 number 3', '[2050-01-01]');
        Observer.Expect('2050 number 4', '[den 1 January 2050]');
        Observer.Expect('2050 number 5', '[20500101]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[den 1 Jan 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_svSE_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'sv-SE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'sv-SE', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[1949-12-31 23:59]');
        Observer.Expect('1949 number 1', '[1949-12-31 23:59:59,123]');
        Observer.Expect('1949 number 2', '[1949-12-31 23:59]');
        Observer.Expect('1949 number 3', '[1949-12-31 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[24-03-05 09:05]');
        Observer.Expect('2024 number 1', '[24-03-05 09:05:07]');
        Observer.Expect('2024 number 2', '[24-03-05 09:05]');
        Observer.Expect('2024 number 3', '[24-03-05 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[2050-01-01 00:00]');
        Observer.Expect('2050 number 1', '[2050-01-01 00:00:00]');
        Observer.Expect('2050 number 2', '[2050-01-01 00:00]');
        Observer.Expect('2050 number 3', '[2050-01-01 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_svSE_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, after CurrReport.FormatRegion := 'sv-SE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'sv-SE', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_svSE_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, after CurrReport.FormatRegion := 'sv-SE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'sv-SE', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C1949-12-31]');
        Observer.Expect('1949 number 1', '[C1949-12-31]');
        Observer.Expect('1949 number 2', '[19491231CD]');
        Observer.Expect('1949 number 3', '[C1949-12-31]');
        Observer.Expect('1949 number 4', '[Cden 31 December 1949]');
        Observer.Expect('1949 number 5', '[C19491231]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[den 31 Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C24-12-31]');
        Observer.Expect('2024 number 1', '[C24-12-31]');
        Observer.Expect('2024 number 2', '[241231CD]');
        Observer.Expect('2024 number 3', '[C24-12-31]');
        Observer.Expect('2024 number 4', '[Cden 31 December 2024]');
        Observer.Expect('2024 number 5', '[C241231]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[den 31 Dec 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C2050-12-31]');
        Observer.Expect('2050 number 1', '[C2050-12-31]');
        Observer.Expect('2050 number 2', '[20501231CD]');
        Observer.Expect('2050 number 3', '[C2050-12-31]');
        Observer.Expect('2050 number 4', '[Cden 31 December 2050]');
        Observer.Expect('2050 number 5', '[C20501231]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[den 31 Dec 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[194]');
        Observer.Expect('1949-12-31 length 8', '[1949-12-]');
        Observer.Expect('1949-12-31 length 9', '[1949-12-3]');
        Observer.Expect('1949-12-31 length 10', '[1949-12-31]');
        Observer.Expect('1949-12-31 length 12', '[  1949-12-31]');
        Observer.Expect('1949-12-31 length -3', '[194]');
        Observer.Expect('1949-12-31 length -12', '[1949-12-31]');
        Observer.Expect('2000-03-05 length 3', '[00-]');
        Observer.Expect('2000-03-05 length 8', '[00-03-05]');
        Observer.Expect('2000-03-05 length 9', '[ 00-03-05]');
        Observer.Expect('2000-03-05 length 10', '[  00-03-05]');
        Observer.Expect('2000-03-05 length 12', '[    00-03-05]');
        Observer.Expect('2000-03-05 length -3', '[00-]');
        Observer.Expect('2000-03-05 length -12', '[00-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_svSE_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, after CurrReport.FormatRegion := 'sv-SE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 0, 'sv-SE');
        Observer.Expect('0005-03-05', '0005-03-05#');
        Observer.Expect('0999-03-05', '0999-03-05#');
        Observer.Expect('1000-03-05', '1000-03-05#');
        Observer.Expect('1753-03-05', '1753-03-05#1753-03-05 09:05:07');
        Observer.Expect('1899-12-31', '1899-12-31#1899-12-31 09:05:07');
        Observer.Expect('1900-03-05', '1900-03-05#1900-03-05 09:05:07');
        Observer.Expect('1949-12-31', '1949-12-31#1949-12-31 09:05:07');
        Observer.Expect('1950-01-01', '1950-01-01#1950-01-01 09:05:07');
        Observer.Expect('1999-12-31', '1999-12-31#1999-12-31 09:05:07');
        Observer.Expect('2000-03-05', '2000-03-05#2000-03-05 09:05:07');
        Observer.Expect('2049-12-31', '2049-12-31#2049-12-31 09:05:07');
        Observer.Expect('2050-01-01', '2050-01-01#2050-01-01 09:05:07');
        Observer.Expect('2100-03-05', '2100-03-05#2100-03-05 09:05:07');
        Observer.Expect('9999-03-05', '9999-03-05#9999-03-05 09:05:07');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nbNO_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, after CurrReport.FormatRegion := 'nb-NO'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nb-NO', 'DateYears');
        Observer.Expect('0005-03-05', '05.03.0005 05.03.0005 05.03.0005');
        Observer.Expect('0999-03-05', '05.03.0999 05.03.0999 05.03.0999');
        Observer.Expect('1000-03-05', '05.03.1000 05.03.1000 05.03.1000');
        Observer.Expect('1753-03-05', '05.03.1753 05.03.1753 05.03.1753');
        Observer.Expect('1899-12-31', '31.12.1899 31.12.1899 31.12.1899');
        Observer.Expect('1900-03-05', '05.03.1900 05.03.1900 05.03.1900');
        Observer.Expect('1949-12-31', '31.12.1949 31.12.1949 31.12.1949');
        Observer.Expect('1950-01-01', '01.01.50 01.01.50 01.01.50');
        Observer.Expect('1999-12-31', '31.12.99 31.12.99 31.12.99');
        Observer.Expect('2000-03-05', '05.03.00 05.03.00 05.03.00');
        Observer.Expect('2049-12-31', '31.12.49 31.12.49 31.12.49');
        Observer.Expect('2050-01-01', '01.01.2050 01.01.2050 01.01.2050');
        Observer.Expect('2100-03-05', '05.03.2100 05.03.2100 05.03.2100');
        Observer.Expect('9999-03-05', '05.03.9999 05.03.9999 05.03.9999');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nbNO_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, after CurrReport.FormatRegion := 'nb-NO'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nb-NO', 'DateTimeYears');
        Observer.Expect('1753-03-05', '05.03.1753 09:05');
        Observer.Expect('1899-12-31', '31.12.1899 09:05');
        Observer.Expect('1900-03-05', '05.03.1900 09:05');
        Observer.Expect('1949-12-31', '31.12.1949 09:05');
        Observer.Expect('1950-01-01', '01.01.50 09:05');
        Observer.Expect('1999-12-31', '31.12.99 09:05');
        Observer.Expect('2000-03-05', '05.03.00 09:05');
        Observer.Expect('2049-12-31', '31.12.49 09:05');
        Observer.Expect('2050-01-01', '01.01.2050 09:05');
        Observer.Expect('2100-03-05', '05.03.2100 09:05');
        Observer.Expect('9999-03-05', '05.03.9999 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nbNO_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'nb-NO'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nb-NO', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31.12.1949]');
        Observer.Expect('1949 number 1', '[31.12.1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949.12.31]');
        Observer.Expect('1949 number 4', '[31. December 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31. Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05.03.24]');
        Observer.Expect('2024 number 1', '[05.03.24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24.03.05]');
        Observer.Expect('2024 number 4', '[5. March 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5. Mar 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01.01.2050]');
        Observer.Expect('2050 number 1', '[01.01.2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050.01.01]');
        Observer.Expect('2050 number 4', '[1. January 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1. Jan 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nbNO_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'nb-NO'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nb-NO', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31.12.1949 23:59]');
        Observer.Expect('1949 number 1', '[31.12.1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31.12.1949 23:59]');
        Observer.Expect('1949 number 3', '[31.12.1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05.03.24 09:05]');
        Observer.Expect('2024 number 1', '[05.03.24 09:05:07]');
        Observer.Expect('2024 number 2', '[05.03.24 09:05]');
        Observer.Expect('2024 number 3', '[05.03.24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01.01.2050 00:00]');
        Observer.Expect('2050 number 1', '[01.01.2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01.01.2050 00:00]');
        Observer.Expect('2050 number 3', '[01.01.2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nbNO_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, after CurrReport.FormatRegion := 'nb-NO'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nb-NO', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nbNO_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, after CurrReport.FormatRegion := 'nb-NO'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nb-NO', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C31.12.1949]');
        Observer.Expect('1949 number 1', '[C31.12.1949]');
        Observer.Expect('1949 number 2', '[31121949CD]');
        Observer.Expect('1949 number 3', '[C1949.12.31]');
        Observer.Expect('1949 number 4', '[C31. December 1949]');
        Observer.Expect('1949 number 5', '[C31121949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[31. Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C31.12.24]');
        Observer.Expect('2024 number 1', '[C31.12.24]');
        Observer.Expect('2024 number 2', '[311224CD]');
        Observer.Expect('2024 number 3', '[C24.12.31]');
        Observer.Expect('2024 number 4', '[C31. December 2024]');
        Observer.Expect('2024 number 5', '[C311224]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[31. Dec 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C31.12.2050]');
        Observer.Expect('2050 number 1', '[C31.12.2050]');
        Observer.Expect('2050 number 2', '[31122050CD]');
        Observer.Expect('2050 number 3', '[C2050.12.31]');
        Observer.Expect('2050 number 4', '[C31. December 2050]');
        Observer.Expect('2050 number 5', '[C31122050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[31. Dec 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31.]');
        Observer.Expect('1949-12-31 length 8', '[31.12.19]');
        Observer.Expect('1949-12-31 length 9', '[31.12.194]');
        Observer.Expect('1949-12-31 length 10', '[31.12.1949]');
        Observer.Expect('1949-12-31 length 12', '[  31.12.1949]');
        Observer.Expect('1949-12-31 length -3', '[31.]');
        Observer.Expect('1949-12-31 length -12', '[31.12.1949]');
        Observer.Expect('2000-03-05 length 3', '[05.]');
        Observer.Expect('2000-03-05 length 8', '[05.03.00]');
        Observer.Expect('2000-03-05 length 9', '[ 05.03.00]');
        Observer.Expect('2000-03-05 length 10', '[  05.03.00]');
        Observer.Expect('2000-03-05 length 12', '[    05.03.00]');
        Observer.Expect('2000-03-05 length -3', '[05.]');
        Observer.Expect('2000-03-05 length -12', '[05.03.00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nbNO_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, after CurrReport.FormatRegion := 'nb-NO'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 0, 'nb-NO');
        Observer.Expect('0005-03-05', '05.03.0005#');
        Observer.Expect('0999-03-05', '05.03.0999#');
        Observer.Expect('1000-03-05', '05.03.1000#');
        Observer.Expect('1753-03-05', '05.03.1753#05.03.1753 09:05:07');
        Observer.Expect('1899-12-31', '31.12.1899#31.12.1899 09:05:07');
        Observer.Expect('1900-03-05', '05.03.1900#05.03.1900 09:05:07');
        Observer.Expect('1949-12-31', '31.12.1949#31.12.1949 09:05:07');
        Observer.Expect('1950-01-01', '01.01.1950#01.01.1950 09:05:07');
        Observer.Expect('1999-12-31', '31.12.1999#31.12.1999 09:05:07');
        Observer.Expect('2000-03-05', '05.03.2000#05.03.2000 09:05:07');
        Observer.Expect('2049-12-31', '31.12.2049#31.12.2049 09:05:07');
        Observer.Expect('2050-01-01', '01.01.2050#01.01.2050 09:05:07');
        Observer.Expect('2100-03-05', '05.03.2100#05.03.2100 09:05:07');
        Observer.Expect('9999-03-05', '05.03.9999#05.03.9999 09:05:07');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esEStradnl_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, after CurrReport.FormatRegion := 'es-ES_tradnl' after CurrReport.Language := 1034.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1034, 'es-ES_tradnl', 'DateYears');
        Observer.Expect('0005-03-05', '05/03/0005 05/03/0005 05/03/0005');
        Observer.Expect('0999-03-05', '05/03/0999 05/03/0999 05/03/0999');
        Observer.Expect('1000-03-05', '05/03/1000 05/03/1000 05/03/1000');
        Observer.Expect('1753-03-05', '05/03/1753 05/03/1753 05/03/1753');
        Observer.Expect('1899-12-31', '31/12/1899 31/12/1899 31/12/1899');
        Observer.Expect('1900-03-05', '05/03/1900 05/03/1900 05/03/1900');
        Observer.Expect('1949-12-31', '31/12/1949 31/12/1949 31/12/1949');
        Observer.Expect('1950-01-01', '01/01/50 01/01/50 01/01/50');
        Observer.Expect('1999-12-31', '31/12/99 31/12/99 31/12/99');
        Observer.Expect('2000-03-05', '05/03/00 05/03/00 05/03/00');
        Observer.Expect('2049-12-31', '31/12/49 31/12/49 31/12/49');
        Observer.Expect('2050-01-01', '01/01/2050 01/01/2050 01/01/2050');
        Observer.Expect('2100-03-05', '05/03/2100 05/03/2100 05/03/2100');
        Observer.Expect('9999-03-05', '05/03/9999 05/03/9999 05/03/9999');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esEStradnl_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, after CurrReport.FormatRegion := 'es-ES_tradnl' after CurrReport.Language := 1034.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1034, 'es-ES_tradnl', 'DateTimeYears');
        Observer.Expect('1753-03-05', '05/03/1753 09:05');
        Observer.Expect('1899-12-31', '31/12/1899 09:05');
        Observer.Expect('1900-03-05', '05/03/1900 09:05');
        Observer.Expect('1949-12-31', '31/12/1949 09:05');
        Observer.Expect('1950-01-01', '01/01/50 09:05');
        Observer.Expect('1999-12-31', '31/12/99 09:05');
        Observer.Expect('2000-03-05', '05/03/00 09:05');
        Observer.Expect('2049-12-31', '31/12/49 09:05');
        Observer.Expect('2050-01-01', '01/01/2050 09:05');
        Observer.Expect('2100-03-05', '05/03/2100 09:05');
        Observer.Expect('9999-03-05', '05/03/9999 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esEStradnl_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'es-ES_tradnl' after CurrReport.Language := 1034.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1034, 'es-ES_tradnl', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949]');
        Observer.Expect('1949 number 1', '[31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949/12/31]');
        Observer.Expect('1949 number 4', '[31 de diciembre de 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31 de dic. de 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05/03/24]');
        Observer.Expect('2024 number 1', '[05/03/24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24/03/05]');
        Observer.Expect('2024 number 4', '[5 de marzo de 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5 de mar. de 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01/01/2050]');
        Observer.Expect('2050 number 1', '[01/01/2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050/01/01]');
        Observer.Expect('2050 number 4', '[1 de enero de 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1 de ene. de 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esEStradnl_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'es-ES_tradnl' after CurrReport.Language := 1034.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1034, 'es-ES_tradnl', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 1', '[31/12/1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 3', '[31/12/1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05/03/24 09:05]');
        Observer.Expect('2024 number 1', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 2', '[05/03/24 09:05]');
        Observer.Expect('2024 number 3', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 1', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 3', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esEStradnl_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, after CurrReport.FormatRegion := 'es-ES_tradnl' after CurrReport.Language := 1034.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1034, 'es-ES_tradnl', 'TimeNumbers');
        Observer.Expect('morning number 0', '[ 9:05:07]');
        Observer.Expect('morning number 1', '[ 9:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[ 0:00:00]');
        Observer.Expect('midnight number 1', '[ 0:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esEStradnl_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, after CurrReport.FormatRegion := 'es-ES_tradnl' after CurrReport.Language := 1034.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1034, 'es-ES_tradnl', 'ClosingDates');
        Observer.Expect('1949 number 0', '[U31/12/1949]');
        Observer.Expect('1949 number 1', '[U31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949UD]');
        Observer.Expect('1949 number 3', '[U1949/12/31]');
        Observer.Expect('1949 number 4', '[U31 de diciembre de 1949]');
        Observer.Expect('1949 number 5', '[U31121949]');
        Observer.Expect('1949 number 6', '[U19491231]');
        Observer.Expect('1949 number 7', '[31 de dic. de 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[U31/12/24]');
        Observer.Expect('2024 number 1', '[U31/12/24]');
        Observer.Expect('2024 number 2', '[311224UD]');
        Observer.Expect('2024 number 3', '[U24/12/31]');
        Observer.Expect('2024 number 4', '[U31 de diciembre de 2024]');
        Observer.Expect('2024 number 5', '[U311224]');
        Observer.Expect('2024 number 6', '[U241231]');
        Observer.Expect('2024 number 7', '[31 de dic. de 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[U31/12/2050]');
        Observer.Expect('2050 number 1', '[U31/12/2050]');
        Observer.Expect('2050 number 2', '[31122050UD]');
        Observer.Expect('2050 number 3', '[U2050/12/31]');
        Observer.Expect('2050 number 4', '[U31 de diciembre de 2050]');
        Observer.Expect('2050 number 5', '[U31122050]');
        Observer.Expect('2050 number 6', '[U20501231]');
        Observer.Expect('2050 number 7', '[31 de dic. de 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31/]');
        Observer.Expect('1949-12-31 length 8', '[31/12/19]');
        Observer.Expect('1949-12-31 length 9', '[31/12/194]');
        Observer.Expect('1949-12-31 length 10', '[31/12/1949]');
        Observer.Expect('1949-12-31 length 12', '[  31/12/1949]');
        Observer.Expect('1949-12-31 length -3', '[31/]');
        Observer.Expect('1949-12-31 length -12', '[31/12/1949]');
        Observer.Expect('2000-03-05 length 3', '[05/]');
        Observer.Expect('2000-03-05 length 8', '[05/03/00]');
        Observer.Expect('2000-03-05 length 9', '[ 05/03/00]');
        Observer.Expect('2000-03-05 length 10', '[  05/03/00]');
        Observer.Expect('2000-03-05 length 12', '[    05/03/00]');
        Observer.Expect('2000-03-05 length -3', '[05/]');
        Observer.Expect('2000-03-05 length -12', '[05/03/00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esEStradnl_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, after CurrReport.FormatRegion := 'es-ES_tradnl' after CurrReport.Language := 1034.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 1034, 'es-ES_tradnl');
        Observer.Expect('0005-03-05', '05/03/0005#');
        Observer.Expect('0999-03-05', '05/03/0999#');
        Observer.Expect('1000-03-05', '05/03/1000#');
        Observer.Expect('1753-03-05', '05/03/1753#05/03/1753 9:05:07');
        Observer.Expect('1899-12-31', '31/12/1899#31/12/1899 9:05:07');
        Observer.Expect('1900-03-05', '05/03/1900#05/03/1900 9:05:07');
        Observer.Expect('1949-12-31', '31/12/1949#31/12/1949 9:05:07');
        Observer.Expect('1950-01-01', '01/01/1950#01/01/1950 9:05:07');
        Observer.Expect('1999-12-31', '31/12/1999#31/12/1999 9:05:07');
        Observer.Expect('2000-03-05', '05/03/2000#05/03/2000 9:05:07');
        Observer.Expect('2049-12-31', '31/12/2049#31/12/2049 9:05:07');
        Observer.Expect('2050-01-01', '01/01/2050#01/01/2050 9:05:07');
        Observer.Expect('2100-03-05', '05/03/2100#05/03/2100 9:05:07');
        Observer.Expect('9999-03-05', '05/03/9999#05/03/9999 9:05:07');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deAT_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, after CurrReport.FormatRegion := 'de-AT' after CurrReport.Language := 3079.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 3079, 'de-AT', 'DateYears');
        Observer.Expect('0005-03-05', '05.03.0005 05.03.0005 05.03.0005');
        Observer.Expect('0999-03-05', '05.03.0999 05.03.0999 05.03.0999');
        Observer.Expect('1000-03-05', '05.03.1000 05.03.1000 05.03.1000');
        Observer.Expect('1753-03-05', '05.03.1753 05.03.1753 05.03.1753');
        Observer.Expect('1899-12-31', '31.12.1899 31.12.1899 31.12.1899');
        Observer.Expect('1900-03-05', '05.03.1900 05.03.1900 05.03.1900');
        Observer.Expect('1949-12-31', '31.12.1949 31.12.1949 31.12.1949');
        Observer.Expect('1950-01-01', '01.01.50 01.01.50 01.01.50');
        Observer.Expect('1999-12-31', '31.12.99 31.12.99 31.12.99');
        Observer.Expect('2000-03-05', '05.03.00 05.03.00 05.03.00');
        Observer.Expect('2049-12-31', '31.12.49 31.12.49 31.12.49');
        Observer.Expect('2050-01-01', '01.01.2050 01.01.2050 01.01.2050');
        Observer.Expect('2100-03-05', '05.03.2100 05.03.2100 05.03.2100');
        Observer.Expect('9999-03-05', '05.03.9999 05.03.9999 05.03.9999');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deAT_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, after CurrReport.FormatRegion := 'de-AT' after CurrReport.Language := 3079.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 3079, 'de-AT', 'DateTimeYears');
        Observer.Expect('1753-03-05', '05.03.1753 09:05');
        Observer.Expect('1899-12-31', '31.12.1899 09:05');
        Observer.Expect('1900-03-05', '05.03.1900 09:05');
        Observer.Expect('1949-12-31', '31.12.1949 09:05');
        Observer.Expect('1950-01-01', '01.01.50 09:05');
        Observer.Expect('1999-12-31', '31.12.99 09:05');
        Observer.Expect('2000-03-05', '05.03.00 09:05');
        Observer.Expect('2049-12-31', '31.12.49 09:05');
        Observer.Expect('2050-01-01', '01.01.2050 09:05');
        Observer.Expect('2100-03-05', '05.03.2100 09:05');
        Observer.Expect('9999-03-05', '05.03.9999 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deAT_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'de-AT' after CurrReport.Language := 3079.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 3079, 'de-AT', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31.12.1949]');
        Observer.Expect('1949 number 1', '[31.12.1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949.12.31]');
        Observer.Expect('1949 number 4', '[31. Dezember 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31. Dez. 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05.03.24]');
        Observer.Expect('2024 number 1', '[05.03.24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24.03.05]');
        Observer.Expect('2024 number 4', '[5. März 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5. März 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01.01.2050]');
        Observer.Expect('2050 number 1', '[01.01.2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050.01.01]');
        Observer.Expect('2050 number 4', '[1. Jänner 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1. Jän. 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deAT_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'de-AT' after CurrReport.Language := 3079.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 3079, 'de-AT', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31.12.1949 23:59]');
        Observer.Expect('1949 number 1', '[31.12.1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31.12.1949 23:59]');
        Observer.Expect('1949 number 3', '[31.12.1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05.03.24 09:05]');
        Observer.Expect('2024 number 1', '[05.03.24 09:05:07]');
        Observer.Expect('2024 number 2', '[05.03.24 09:05]');
        Observer.Expect('2024 number 3', '[05.03.24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01.01.2050 00:00]');
        Observer.Expect('2050 number 1', '[01.01.2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01.01.2050 00:00]');
        Observer.Expect('2050 number 3', '[01.01.2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deAT_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, after CurrReport.FormatRegion := 'de-AT' after CurrReport.Language := 3079.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 3079, 'de-AT', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deAT_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, after CurrReport.FormatRegion := 'de-AT' after CurrReport.Language := 3079.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 3079, 'de-AT', 'ClosingDates');
        Observer.Expect('1949 number 0', '[U31.12.1949]');
        Observer.Expect('1949 number 1', '[U31.12.1949]');
        Observer.Expect('1949 number 2', '[31121949UD]');
        Observer.Expect('1949 number 3', '[U1949.12.31]');
        Observer.Expect('1949 number 4', '[U31. Dezember 1949]');
        Observer.Expect('1949 number 5', '[U31121949]');
        Observer.Expect('1949 number 6', '[U19491231]');
        Observer.Expect('1949 number 7', '[31. Dez. 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[U31.12.24]');
        Observer.Expect('2024 number 1', '[U31.12.24]');
        Observer.Expect('2024 number 2', '[311224UD]');
        Observer.Expect('2024 number 3', '[U24.12.31]');
        Observer.Expect('2024 number 4', '[U31. Dezember 2024]');
        Observer.Expect('2024 number 5', '[U311224]');
        Observer.Expect('2024 number 6', '[U241231]');
        Observer.Expect('2024 number 7', '[31. Dez. 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[U31.12.2050]');
        Observer.Expect('2050 number 1', '[U31.12.2050]');
        Observer.Expect('2050 number 2', '[31122050UD]');
        Observer.Expect('2050 number 3', '[U2050.12.31]');
        Observer.Expect('2050 number 4', '[U31. Dezember 2050]');
        Observer.Expect('2050 number 5', '[U31122050]');
        Observer.Expect('2050 number 6', '[U20501231]');
        Observer.Expect('2050 number 7', '[31. Dez. 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31.]');
        Observer.Expect('1949-12-31 length 8', '[31.12.19]');
        Observer.Expect('1949-12-31 length 9', '[31.12.194]');
        Observer.Expect('1949-12-31 length 10', '[31.12.1949]');
        Observer.Expect('1949-12-31 length 12', '[  31.12.1949]');
        Observer.Expect('1949-12-31 length -3', '[31.]');
        Observer.Expect('1949-12-31 length -12', '[31.12.1949]');
        Observer.Expect('2000-03-05 length 3', '[05.]');
        Observer.Expect('2000-03-05 length 8', '[05.03.00]');
        Observer.Expect('2000-03-05 length 9', '[ 05.03.00]');
        Observer.Expect('2000-03-05 length 10', '[  05.03.00]');
        Observer.Expect('2000-03-05 length 12', '[    05.03.00]');
        Observer.Expect('2000-03-05 length -3', '[05.]');
        Observer.Expect('2000-03-05 length -12', '[05.03.00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deAT_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, after CurrReport.FormatRegion := 'de-AT' after CurrReport.Language := 3079.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 3079, 'de-AT');
        Observer.Expect('0005-03-05', '05.03.0005#');
        Observer.Expect('0999-03-05', '05.03.0999#');
        Observer.Expect('1000-03-05', '05.03.1000#');
        Observer.Expect('1753-03-05', '05.03.1753#05.03.1753 09:05:07');
        Observer.Expect('1899-12-31', '31.12.1899#31.12.1899 09:05:07');
        Observer.Expect('1900-03-05', '05.03.1900#05.03.1900 09:05:07');
        Observer.Expect('1949-12-31', '31.12.1949#31.12.1949 09:05:07');
        Observer.Expect('1950-01-01', '01.01.1950#01.01.1950 09:05:07');
        Observer.Expect('1999-12-31', '31.12.1999#31.12.1999 09:05:07');
        Observer.Expect('2000-03-05', '05.03.2000#05.03.2000 09:05:07');
        Observer.Expect('2049-12-31', '31.12.2049#31.12.2049 09:05:07');
        Observer.Expect('2050-01-01', '01.01.2050#01.01.2050 09:05:07');
        Observer.Expect('2100-03-05', '05.03.2100#05.03.2100 09:05:07');
        Observer.Expect('9999-03-05', '05.03.9999#05.03.9999 09:05:07');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlBE_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, after CurrReport.FormatRegion := 'nl-BE' after CurrReport.Language := 2067.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2067, 'nl-BE', 'DateYears');
        Observer.Expect('0005-03-05', '05/03/0005 05/03/0005 05/03/0005');
        Observer.Expect('0999-03-05', '05/03/0999 05/03/0999 05/03/0999');
        Observer.Expect('1000-03-05', '05/03/1000 05/03/1000 05/03/1000');
        Observer.Expect('1753-03-05', '05/03/1753 05/03/1753 05/03/1753');
        Observer.Expect('1899-12-31', '31/12/1899 31/12/1899 31/12/1899');
        Observer.Expect('1900-03-05', '05/03/1900 05/03/1900 05/03/1900');
        Observer.Expect('1949-12-31', '31/12/1949 31/12/1949 31/12/1949');
        Observer.Expect('1950-01-01', '01/01/50 01/01/50 01/01/50');
        Observer.Expect('1999-12-31', '31/12/99 31/12/99 31/12/99');
        Observer.Expect('2000-03-05', '05/03/00 05/03/00 05/03/00');
        Observer.Expect('2049-12-31', '31/12/49 31/12/49 31/12/49');
        Observer.Expect('2050-01-01', '01/01/2050 01/01/2050 01/01/2050');
        Observer.Expect('2100-03-05', '05/03/2100 05/03/2100 05/03/2100');
        Observer.Expect('9999-03-05', '05/03/9999 05/03/9999 05/03/9999');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlBE_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, after CurrReport.FormatRegion := 'nl-BE' after CurrReport.Language := 2067.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2067, 'nl-BE', 'DateTimeYears');
        Observer.Expect('1753-03-05', '05/03/1753 09:05');
        Observer.Expect('1899-12-31', '31/12/1899 09:05');
        Observer.Expect('1900-03-05', '05/03/1900 09:05');
        Observer.Expect('1949-12-31', '31/12/1949 09:05');
        Observer.Expect('1950-01-01', '01/01/50 09:05');
        Observer.Expect('1999-12-31', '31/12/99 09:05');
        Observer.Expect('2000-03-05', '05/03/00 09:05');
        Observer.Expect('2049-12-31', '31/12/49 09:05');
        Observer.Expect('2050-01-01', '01/01/2050 09:05');
        Observer.Expect('2100-03-05', '05/03/2100 09:05');
        Observer.Expect('9999-03-05', '05/03/9999 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlBE_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'nl-BE' after CurrReport.Language := 2067.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2067, 'nl-BE', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949]');
        Observer.Expect('1949 number 1', '[31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949/12/31]');
        Observer.Expect('1949 number 4', '[31 december 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31 dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05/03/24]');
        Observer.Expect('2024 number 1', '[05/03/24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24/03/05]');
        Observer.Expect('2024 number 4', '[5 maart 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5 mrt 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01/01/2050]');
        Observer.Expect('2050 number 1', '[01/01/2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050/01/01]');
        Observer.Expect('2050 number 4', '[1 januari 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1 jan 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlBE_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'nl-BE' after CurrReport.Language := 2067.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2067, 'nl-BE', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 1', '[31/12/1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 3', '[31/12/1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05/03/24 09:05]');
        Observer.Expect('2024 number 1', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 2', '[05/03/24 09:05]');
        Observer.Expect('2024 number 3', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 1', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 3', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlBE_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, after CurrReport.FormatRegion := 'nl-BE' after CurrReport.Language := 2067.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2067, 'nl-BE', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlBE_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, after CurrReport.FormatRegion := 'nl-BE' after CurrReport.Language := 2067.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2067, 'nl-BE', 'ClosingDates');
        Observer.Expect('1949 number 0', '[U31/12/1949]');
        Observer.Expect('1949 number 1', '[U31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949UD]');
        Observer.Expect('1949 number 3', '[U1949/12/31]');
        Observer.Expect('1949 number 4', '[U31 december 1949]');
        Observer.Expect('1949 number 5', '[U31121949]');
        Observer.Expect('1949 number 6', '[U19491231]');
        Observer.Expect('1949 number 7', '[31 dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[U31/12/24]');
        Observer.Expect('2024 number 1', '[U31/12/24]');
        Observer.Expect('2024 number 2', '[311224UD]');
        Observer.Expect('2024 number 3', '[U24/12/31]');
        Observer.Expect('2024 number 4', '[U31 december 2024]');
        Observer.Expect('2024 number 5', '[U311224]');
        Observer.Expect('2024 number 6', '[U241231]');
        Observer.Expect('2024 number 7', '[31 dec 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[U31/12/2050]');
        Observer.Expect('2050 number 1', '[U31/12/2050]');
        Observer.Expect('2050 number 2', '[31122050UD]');
        Observer.Expect('2050 number 3', '[U2050/12/31]');
        Observer.Expect('2050 number 4', '[U31 december 2050]');
        Observer.Expect('2050 number 5', '[U31122050]');
        Observer.Expect('2050 number 6', '[U20501231]');
        Observer.Expect('2050 number 7', '[31 dec 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31/]');
        Observer.Expect('1949-12-31 length 8', '[31/12/19]');
        Observer.Expect('1949-12-31 length 9', '[31/12/194]');
        Observer.Expect('1949-12-31 length 10', '[31/12/1949]');
        Observer.Expect('1949-12-31 length 12', '[  31/12/1949]');
        Observer.Expect('1949-12-31 length -3', '[31/]');
        Observer.Expect('1949-12-31 length -12', '[31/12/1949]');
        Observer.Expect('2000-03-05 length 3', '[05/]');
        Observer.Expect('2000-03-05 length 8', '[05/03/00]');
        Observer.Expect('2000-03-05 length 9', '[ 05/03/00]');
        Observer.Expect('2000-03-05 length 10', '[  05/03/00]');
        Observer.Expect('2000-03-05 length 12', '[    05/03/00]');
        Observer.Expect('2000-03-05 length -3', '[05/]');
        Observer.Expect('2000-03-05 length -12', '[05/03/00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlBE_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, after CurrReport.FormatRegion := 'nl-BE' after CurrReport.Language := 2067.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 2067, 'nl-BE');
        Observer.Expect('0005-03-05', '5/03/0005#');
        Observer.Expect('0999-03-05', '5/03/0999#');
        Observer.Expect('1000-03-05', '5/03/1000#');
        Observer.Expect('1753-03-05', '5/03/1753#5/03/1753 09:05:07');
        Observer.Expect('1899-12-31', '31/12/1899#31/12/1899 09:05:07');
        Observer.Expect('1900-03-05', '5/03/1900#5/03/1900 09:05:07');
        Observer.Expect('1949-12-31', '31/12/1949#31/12/1949 09:05:07');
        Observer.Expect('1950-01-01', '1/01/1950#1/01/1950 09:05:07');
        Observer.Expect('1999-12-31', '31/12/1999#31/12/1999 09:05:07');
        Observer.Expect('2000-03-05', '5/03/2000#5/03/2000 09:05:07');
        Observer.Expect('2049-12-31', '31/12/2049#31/12/2049 09:05:07');
        Observer.Expect('2050-01-01', '1/01/2050#1/01/2050 09:05:07');
        Observer.Expect('2100-03-05', '5/03/2100#5/03/2100 09:05:07');
        Observer.Expect('9999-03-05', '5/03/9999#5/03/9999 09:05:07');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frBE_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, after CurrReport.FormatRegion := 'fr-BE' after CurrReport.Language := 2060.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2060, 'fr-BE', 'DateYears');
        Observer.Expect('0005-03-05', '05/03/0005 05/03/0005 05/03/0005');
        Observer.Expect('0999-03-05', '05/03/0999 05/03/0999 05/03/0999');
        Observer.Expect('1000-03-05', '05/03/1000 05/03/1000 05/03/1000');
        Observer.Expect('1753-03-05', '05/03/1753 05/03/1753 05/03/1753');
        Observer.Expect('1899-12-31', '31/12/1899 31/12/1899 31/12/1899');
        Observer.Expect('1900-03-05', '05/03/1900 05/03/1900 05/03/1900');
        Observer.Expect('1949-12-31', '31/12/1949 31/12/1949 31/12/1949');
        Observer.Expect('1950-01-01', '01/01/50 01/01/50 01/01/50');
        Observer.Expect('1999-12-31', '31/12/99 31/12/99 31/12/99');
        Observer.Expect('2000-03-05', '05/03/00 05/03/00 05/03/00');
        Observer.Expect('2049-12-31', '31/12/49 31/12/49 31/12/49');
        Observer.Expect('2050-01-01', '01/01/2050 01/01/2050 01/01/2050');
        Observer.Expect('2100-03-05', '05/03/2100 05/03/2100 05/03/2100');
        Observer.Expect('9999-03-05', '05/03/9999 05/03/9999 05/03/9999');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frBE_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, after CurrReport.FormatRegion := 'fr-BE' after CurrReport.Language := 2060.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2060, 'fr-BE', 'DateTimeYears');
        Observer.Expect('1753-03-05', '05/03/1753 09:05');
        Observer.Expect('1899-12-31', '31/12/1899 09:05');
        Observer.Expect('1900-03-05', '05/03/1900 09:05');
        Observer.Expect('1949-12-31', '31/12/1949 09:05');
        Observer.Expect('1950-01-01', '01/01/50 09:05');
        Observer.Expect('1999-12-31', '31/12/99 09:05');
        Observer.Expect('2000-03-05', '05/03/00 09:05');
        Observer.Expect('2049-12-31', '31/12/49 09:05');
        Observer.Expect('2050-01-01', '01/01/2050 09:05');
        Observer.Expect('2100-03-05', '05/03/2100 09:05');
        Observer.Expect('9999-03-05', '05/03/9999 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frBE_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'fr-BE' after CurrReport.Language := 2060.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2060, 'fr-BE', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949]');
        Observer.Expect('1949 number 1', '[31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949/12/31]');
        Observer.Expect('1949 number 4', '[31 décembre 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31 déc. 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05/03/24]');
        Observer.Expect('2024 number 1', '[05/03/24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24/03/05]');
        Observer.Expect('2024 number 4', '[5 mars 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5 mars 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01/01/2050]');
        Observer.Expect('2050 number 1', '[01/01/2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050/01/01]');
        Observer.Expect('2050 number 4', '[1 janvier 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1 janv. 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frBE_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'fr-BE' after CurrReport.Language := 2060.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2060, 'fr-BE', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 1', '[31/12/1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 3', '[31/12/1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05/03/24 09:05]');
        Observer.Expect('2024 number 1', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 2', '[05/03/24 09:05]');
        Observer.Expect('2024 number 3', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 1', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 3', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frBE_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, after CurrReport.FormatRegion := 'fr-BE' after CurrReport.Language := 2060.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2060, 'fr-BE', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frBE_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, after CurrReport.FormatRegion := 'fr-BE' after CurrReport.Language := 2060.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2060, 'fr-BE', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C31/12/1949]');
        Observer.Expect('1949 number 1', '[C31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949CD]');
        Observer.Expect('1949 number 3', '[C1949/12/31]');
        Observer.Expect('1949 number 4', '[C31 décembre 1949]');
        Observer.Expect('1949 number 5', '[C31121949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[31 déc. 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C31/12/24]');
        Observer.Expect('2024 number 1', '[C31/12/24]');
        Observer.Expect('2024 number 2', '[311224CD]');
        Observer.Expect('2024 number 3', '[C24/12/31]');
        Observer.Expect('2024 number 4', '[C31 décembre 2024]');
        Observer.Expect('2024 number 5', '[C311224]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[31 déc. 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C31/12/2050]');
        Observer.Expect('2050 number 1', '[C31/12/2050]');
        Observer.Expect('2050 number 2', '[31122050CD]');
        Observer.Expect('2050 number 3', '[C2050/12/31]');
        Observer.Expect('2050 number 4', '[C31 décembre 2050]');
        Observer.Expect('2050 number 5', '[C31122050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[31 déc. 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31/]');
        Observer.Expect('1949-12-31 length 8', '[31/12/19]');
        Observer.Expect('1949-12-31 length 9', '[31/12/194]');
        Observer.Expect('1949-12-31 length 10', '[31/12/1949]');
        Observer.Expect('1949-12-31 length 12', '[  31/12/1949]');
        Observer.Expect('1949-12-31 length -3', '[31/]');
        Observer.Expect('1949-12-31 length -12', '[31/12/1949]');
        Observer.Expect('2000-03-05 length 3', '[05/]');
        Observer.Expect('2000-03-05 length 8', '[05/03/00]');
        Observer.Expect('2000-03-05 length 9', '[ 05/03/00]');
        Observer.Expect('2000-03-05 length 10', '[  05/03/00]');
        Observer.Expect('2000-03-05 length 12', '[    05/03/00]');
        Observer.Expect('2000-03-05 length -3', '[05/]');
        Observer.Expect('2000-03-05 length -12', '[05/03/00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frBE_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, after CurrReport.FormatRegion := 'fr-BE' after CurrReport.Language := 2060.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 2060, 'fr-BE');
        Observer.Expect('0005-03-05', '5/03/0005#');
        Observer.Expect('0999-03-05', '5/03/0999#');
        Observer.Expect('1000-03-05', '5/03/1000#');
        Observer.Expect('1753-03-05', '5/03/1753#5/03/1753 09:05:07');
        Observer.Expect('1899-12-31', '31/12/1899#31/12/1899 09:05:07');
        Observer.Expect('1900-03-05', '5/03/1900#5/03/1900 09:05:07');
        Observer.Expect('1949-12-31', '31/12/1949#31/12/1949 09:05:07');
        Observer.Expect('1950-01-01', '1/01/1950#1/01/1950 09:05:07');
        Observer.Expect('1999-12-31', '31/12/1999#31/12/1999 09:05:07');
        Observer.Expect('2000-03-05', '5/03/2000#5/03/2000 09:05:07');
        Observer.Expect('2049-12-31', '31/12/2049#31/12/2049 09:05:07');
        Observer.Expect('2050-01-01', '1/01/2050#1/01/2050 09:05:07');
        Observer.Expect('2100-03-05', '5/03/2100#5/03/2100 09:05:07');
        Observer.Expect('9999-03-05', '5/03/9999#5/03/9999 09:05:07');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frCH_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, after CurrReport.FormatRegion := 'fr-CH' after CurrReport.Language := 4108.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 4108, 'fr-CH', 'DateYears');
        Observer.Expect('0005-03-05', '05.03.0005 05.03.0005 05.03.0005');
        Observer.Expect('0999-03-05', '05.03.0999 05.03.0999 05.03.0999');
        Observer.Expect('1000-03-05', '05.03.1000 05.03.1000 05.03.1000');
        Observer.Expect('1753-03-05', '05.03.1753 05.03.1753 05.03.1753');
        Observer.Expect('1899-12-31', '31.12.1899 31.12.1899 31.12.1899');
        Observer.Expect('1900-03-05', '05.03.1900 05.03.1900 05.03.1900');
        Observer.Expect('1949-12-31', '31.12.1949 31.12.1949 31.12.1949');
        Observer.Expect('1950-01-01', '01.01.50 01.01.50 01.01.50');
        Observer.Expect('1999-12-31', '31.12.99 31.12.99 31.12.99');
        Observer.Expect('2000-03-05', '05.03.00 05.03.00 05.03.00');
        Observer.Expect('2049-12-31', '31.12.49 31.12.49 31.12.49');
        Observer.Expect('2050-01-01', '01.01.2050 01.01.2050 01.01.2050');
        Observer.Expect('2100-03-05', '05.03.2100 05.03.2100 05.03.2100');
        Observer.Expect('9999-03-05', '05.03.9999 05.03.9999 05.03.9999');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frCH_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, after CurrReport.FormatRegion := 'fr-CH' after CurrReport.Language := 4108.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 4108, 'fr-CH', 'DateTimeYears');
        Observer.Expect('1753-03-05', '05.03.1753 09:05');
        Observer.Expect('1899-12-31', '31.12.1899 09:05');
        Observer.Expect('1900-03-05', '05.03.1900 09:05');
        Observer.Expect('1949-12-31', '31.12.1949 09:05');
        Observer.Expect('1950-01-01', '01.01.50 09:05');
        Observer.Expect('1999-12-31', '31.12.99 09:05');
        Observer.Expect('2000-03-05', '05.03.00 09:05');
        Observer.Expect('2049-12-31', '31.12.49 09:05');
        Observer.Expect('2050-01-01', '01.01.2050 09:05');
        Observer.Expect('2100-03-05', '05.03.2100 09:05');
        Observer.Expect('9999-03-05', '05.03.9999 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frCH_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'fr-CH' after CurrReport.Language := 4108.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 4108, 'fr-CH', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31.12.1949]');
        Observer.Expect('1949 number 1', '[31.12.1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949.12.31]');
        Observer.Expect('1949 number 4', '[31 décembre 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31 déc. 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05.03.24]');
        Observer.Expect('2024 number 1', '[05.03.24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24.03.05]');
        Observer.Expect('2024 number 4', '[5 mars 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5 mars 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01.01.2050]');
        Observer.Expect('2050 number 1', '[01.01.2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050.01.01]');
        Observer.Expect('2050 number 4', '[1 janvier 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1 janv. 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frCH_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, after CurrReport.FormatRegion := 'fr-CH' after CurrReport.Language := 4108.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 4108, 'fr-CH', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31.12.1949 23:59]');
        Observer.Expect('1949 number 1', '[31.12.1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31.12.1949 23:59]');
        Observer.Expect('1949 number 3', '[31.12.1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05.03.24 09:05]');
        Observer.Expect('2024 number 1', '[05.03.24 09:05:07]');
        Observer.Expect('2024 number 2', '[05.03.24 09:05]');
        Observer.Expect('2024 number 3', '[05.03.24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01.01.2050 00:00]');
        Observer.Expect('2050 number 1', '[01.01.2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01.01.2050 00:00]');
        Observer.Expect('2050 number 3', '[01.01.2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frCH_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, after CurrReport.FormatRegion := 'fr-CH' after CurrReport.Language := 4108.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 4108, 'fr-CH', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frCH_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, after CurrReport.FormatRegion := 'fr-CH' after CurrReport.Language := 4108.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 4108, 'fr-CH', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C31.12.1949]');
        Observer.Expect('1949 number 1', '[C31.12.1949]');
        Observer.Expect('1949 number 2', '[31121949CD]');
        Observer.Expect('1949 number 3', '[C1949.12.31]');
        Observer.Expect('1949 number 4', '[C31 décembre 1949]');
        Observer.Expect('1949 number 5', '[C31121949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[31 déc. 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C31.12.24]');
        Observer.Expect('2024 number 1', '[C31.12.24]');
        Observer.Expect('2024 number 2', '[311224CD]');
        Observer.Expect('2024 number 3', '[C24.12.31]');
        Observer.Expect('2024 number 4', '[C31 décembre 2024]');
        Observer.Expect('2024 number 5', '[C311224]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[31 déc. 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C31.12.2050]');
        Observer.Expect('2050 number 1', '[C31.12.2050]');
        Observer.Expect('2050 number 2', '[31122050CD]');
        Observer.Expect('2050 number 3', '[C2050.12.31]');
        Observer.Expect('2050 number 4', '[C31 décembre 2050]');
        Observer.Expect('2050 number 5', '[C31122050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[31 déc. 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31.]');
        Observer.Expect('1949-12-31 length 8', '[31.12.19]');
        Observer.Expect('1949-12-31 length 9', '[31.12.194]');
        Observer.Expect('1949-12-31 length 10', '[31.12.1949]');
        Observer.Expect('1949-12-31 length 12', '[  31.12.1949]');
        Observer.Expect('1949-12-31 length -3', '[31.]');
        Observer.Expect('1949-12-31 length -12', '[31.12.1949]');
        Observer.Expect('2000-03-05 length 3', '[05.]');
        Observer.Expect('2000-03-05 length 8', '[05.03.00]');
        Observer.Expect('2000-03-05 length 9', '[ 05.03.00]');
        Observer.Expect('2000-03-05 length 10', '[  05.03.00]');
        Observer.Expect('2000-03-05 length 12', '[    05.03.00]');
        Observer.Expect('2000-03-05 length -3', '[05.]');
        Observer.Expect('2000-03-05 length -12', '[05.03.00]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frCH_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, after CurrReport.FormatRegion := 'fr-CH' after CurrReport.Language := 4108.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 4108, 'fr-CH');
        Observer.Expect('0005-03-05', '05.03.0005#');
        Observer.Expect('0999-03-05', '05.03.0999#');
        Observer.Expect('1000-03-05', '05.03.1000#');
        Observer.Expect('1753-03-05', '05.03.1753#05.03.1753 09:05:07');
        Observer.Expect('1899-12-31', '31.12.1899#31.12.1899 09:05:07');
        Observer.Expect('1900-03-05', '05.03.1900#05.03.1900 09:05:07');
        Observer.Expect('1949-12-31', '31.12.1949#31.12.1949 09:05:07');
        Observer.Expect('1950-01-01', '01.01.1950#01.01.1950 09:05:07');
        Observer.Expect('1999-12-31', '31.12.1999#31.12.1999 09:05:07');
        Observer.Expect('2000-03-05', '05.03.2000#05.03.2000 09:05:07');
        Observer.Expect('2049-12-31', '31.12.2049#31.12.2049 09:05:07');
        Observer.Expect('2050-01-01', '01.01.2050#01.01.2050 09:05:07');
        Observer.Expect('2100-03-05', '05.03.2100#05.03.2100 09:05:07');
        Observer.Expect('9999-03-05', '05.03.9999#05.03.9999 09:05:07');
        Observer.Verify();
    end;

    [Test]
    procedure PropertyDe_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, in a report with FormatRegion = 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates De", 0, '', 'DateYears');
        Observer.Expect('0005-03-05', '05.03.0005 05.03.0005 05.03.0005');
        Observer.Expect('0999-03-05', '05.03.0999 05.03.0999 05.03.0999');
        Observer.Expect('1000-03-05', '05.03.1000 05.03.1000 05.03.1000');
        Observer.Expect('1753-03-05', '05.03.1753 05.03.1753 05.03.1753');
        Observer.Expect('1899-12-31', '31.12.1899 31.12.1899 31.12.1899');
        Observer.Expect('1900-03-05', '05.03.1900 05.03.1900 05.03.1900');
        Observer.Expect('1949-12-31', '31.12.1949 31.12.1949 31.12.1949');
        Observer.Expect('1950-01-01', '01.01.50 01.01.50 01.01.50');
        Observer.Expect('1999-12-31', '31.12.99 31.12.99 31.12.99');
        Observer.Expect('2000-03-05', '05.03.00 05.03.00 05.03.00');
        Observer.Expect('2049-12-31', '31.12.49 31.12.49 31.12.49');
        Observer.Expect('2050-01-01', '01.01.2050 01.01.2050 01.01.2050');
        Observer.Expect('2100-03-05', '05.03.2100 05.03.2100 05.03.2100');
        Observer.Expect('9999-03-05', '05.03.9999 05.03.9999 05.03.9999');
        Observer.Verify();
    end;

    [Test]
    procedure PropertyDe_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, in a report with FormatRegion = 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates De", 0, '', 'DateTimeYears');
        Observer.Expect('1753-03-05', '05.03.1753 09:05');
        Observer.Expect('1899-12-31', '31.12.1899 09:05');
        Observer.Expect('1900-03-05', '05.03.1900 09:05');
        Observer.Expect('1949-12-31', '31.12.1949 09:05');
        Observer.Expect('1950-01-01', '01.01.50 09:05');
        Observer.Expect('1999-12-31', '31.12.99 09:05');
        Observer.Expect('2000-03-05', '05.03.00 09:05');
        Observer.Expect('2049-12-31', '31.12.49 09:05');
        Observer.Expect('2050-01-01', '01.01.2050 09:05');
        Observer.Expect('2100-03-05', '05.03.2100 09:05');
        Observer.Expect('9999-03-05', '05.03.9999 09:05');
        Observer.Verify();
    end;

    [Test]
    procedure PropertyDe_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, in a report with FormatRegion = 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates De", 0, '', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31.12.1949]');
        Observer.Expect('1949 number 1', '[31.12.1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949.12.31]');
        Observer.Expect('1949 number 4', '[31. December 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31. Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05.03.24]');
        Observer.Expect('2024 number 1', '[05.03.24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24.03.05]');
        Observer.Expect('2024 number 4', '[5. March 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5. Mar 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01.01.2050]');
        Observer.Expect('2050 number 1', '[01.01.2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050.01.01]');
        Observer.Expect('2050 number 4', '[1. January 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1. Jan 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure PropertyDe_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, in a report with FormatRegion = 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates De", 0, '', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31.12.1949 23:59]');
        Observer.Expect('1949 number 1', '[31.12.1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31.12.1949 23:59]');
        Observer.Expect('1949 number 3', '[31.12.1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05.03.24 09:05]');
        Observer.Expect('2024 number 1', '[05.03.24 09:05:07]');
        Observer.Expect('2024 number 2', '[05.03.24 09:05]');
        Observer.Expect('2024 number 3', '[05.03.24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01.01.2050 00:00]');
        Observer.Expect('2050 number 1', '[01.01.2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01.01.2050 00:00]');
        Observer.Expect('2050 number 3', '[01.01.2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure PropertyDe_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, in a report with FormatRegion = 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates De", 0, '', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure PropertyDe_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, in a report with FormatRegion = 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates De", 0, '', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C31.12.1949]');
        Observer.Expect('1949 number 1', '[C31.12.1949]');
        Observer.Expect('1949 number 2', '[31121949CD]');
        Observer.Expect('1949 number 3', '[C1949.12.31]');
        Observer.Expect('1949 number 4', '[C31. December 1949]');
        Observer.Expect('1949 number 5', '[C31121949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[31. Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C31.12.24]');
        Observer.Expect('2024 number 1', '[C31.12.24]');
        Observer.Expect('2024 number 2', '[311224CD]');
        Observer.Expect('2024 number 3', '[C24.12.31]');
        Observer.Expect('2024 number 4', '[C31. December 2024]');
        Observer.Expect('2024 number 5', '[C311224]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[31. Dec 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C31.12.2050]');
        Observer.Expect('2050 number 1', '[C31.12.2050]');
        Observer.Expect('2050 number 2', '[31122050CD]');
        Observer.Expect('2050 number 3', '[C2050.12.31]');
        Observer.Expect('2050 number 4', '[C31. December 2050]');
        Observer.Expect('2050 number 5', '[C31122050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[31. Dec 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31.]');
        Observer.Expect('1949-12-31 length 8', '[31.12.19]');
        Observer.Expect('1949-12-31 length 9', '[31.12.194]');
        Observer.Expect('1949-12-31 length 10', '[31.12.1949]');
        Observer.Expect('1949-12-31 length 12', '[  31.12.1949]');
        Observer.Expect('1949-12-31 length -3', '[31.]');
        Observer.Expect('1949-12-31 length -12', '[31.12.1949]');
        Observer.Expect('2000-03-05 length 3', '[05.]');
        Observer.Expect('2000-03-05 length 8', '[05.03.00]');
        Observer.Expect('2000-03-05 length 9', '[ 05.03.00]');
        Observer.Expect('2000-03-05 length 10', '[  05.03.00]');
        Observer.Expect('2000-03-05 length 12', '[    05.03.00]');
        Observer.Expect('2000-03-05 length -3', '[05.]');
        Observer.Expect('2000-03-05 length -12', '[05.03.00]');
        Observer.Verify();
    end;

    [Test]
    procedure PropertyZz_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, in a report with FormatRegion = 'zz-ZZ', a region no culture has.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Zz", 0, '', 'DateYears');
        Observer.Expect('0005-03-05', '03/05/0005 03/05/0005 03/05/0005');
        Observer.Expect('0999-03-05', '03/05/0999 03/05/0999 03/05/0999');
        Observer.Expect('1000-03-05', '03/05/1000 03/05/1000 03/05/1000');
        Observer.Expect('1753-03-05', '03/05/1753 03/05/1753 03/05/1753');
        Observer.Expect('1899-12-31', '12/31/1899 12/31/1899 12/31/1899');
        Observer.Expect('1900-03-05', '03/05/1900 03/05/1900 03/05/1900');
        Observer.Expect('1949-12-31', '12/31/1949 12/31/1949 12/31/1949');
        Observer.Expect('1950-01-01', '01/01/50 01/01/50 01/01/50');
        Observer.Expect('1999-12-31', '12/31/99 12/31/99 12/31/99');
        Observer.Expect('2000-03-05', '03/05/00 03/05/00 03/05/00');
        Observer.Expect('2049-12-31', '12/31/49 12/31/49 12/31/49');
        Observer.Expect('2050-01-01', '01/01/2050 01/01/2050 01/01/2050');
        Observer.Expect('2100-03-05', '03/05/2100 03/05/2100 03/05/2100');
        Observer.Expect('9999-03-05', '03/05/9999 03/05/9999 03/05/9999');
        Observer.Verify();
    end;

    [Test]
    procedure PropertyZz_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, in a report with FormatRegion = 'zz-ZZ', a region no culture has.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Zz", 0, '', 'DateTimeYears');
        Observer.Expect('1753-03-05', '03/05/1753 09:05 AM');
        Observer.Expect('1899-12-31', '12/31/1899 09:05 AM');
        Observer.Expect('1900-03-05', '03/05/1900 09:05 AM');
        Observer.Expect('1949-12-31', '12/31/1949 09:05 AM');
        Observer.Expect('1950-01-01', '01/01/50 09:05 AM');
        Observer.Expect('1999-12-31', '12/31/99 09:05 AM');
        Observer.Expect('2000-03-05', '03/05/00 09:05 AM');
        Observer.Expect('2049-12-31', '12/31/49 09:05 AM');
        Observer.Expect('2050-01-01', '01/01/2050 09:05 AM');
        Observer.Expect('2100-03-05', '03/05/2100 09:05 AM');
        Observer.Expect('9999-03-05', '03/05/9999 09:05 AM');
        Observer.Verify();
    end;

    [Test]
    procedure PropertyZz_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, in a report with FormatRegion = 'zz-ZZ', a region no culture has.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Zz", 0, '', 'DateNumbers');
        Observer.Expect('1949 number 0', '[12/31/1949]');
        Observer.Expect('1949 number 1', '[12/31/1949]');
        Observer.Expect('1949 number 2', '[12311949D]');
        Observer.Expect('1949 number 3', '[1949/12/31]');
        Observer.Expect('1949 number 4', '[December 31, 1949]');
        Observer.Expect('1949 number 5', '[12311949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[Dec 31, 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[03/05/24]');
        Observer.Expect('2024 number 1', '[03/05/24]');
        Observer.Expect('2024 number 2', '[030524D]');
        Observer.Expect('2024 number 3', '[24/03/05]');
        Observer.Expect('2024 number 4', '[March 5, 2024]');
        Observer.Expect('2024 number 5', '[030524]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[Mar 5, 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01/01/2050]');
        Observer.Expect('2050 number 1', '[01/01/2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050/01/01]');
        Observer.Expect('2050 number 4', '[January 1, 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[Jan 1, 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure PropertyZz_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, in a report with FormatRegion = 'zz-ZZ', a region no culture has.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Zz", 0, '', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[12/31/1949 11:59 PM]');
        Observer.Expect('1949 number 1', '[12/31/1949 11:59:59.123 PM]');
        Observer.Expect('1949 number 2', '[12/31/1949 11:59 PM]');
        Observer.Expect('1949 number 3', '[12/31/1949 11:59:59 PM]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[03/05/24 09:05 AM]');
        Observer.Expect('2024 number 1', '[03/05/24 09:05:07 AM]');
        Observer.Expect('2024 number 2', '[03/05/24 09:05 AM]');
        Observer.Expect('2024 number 3', '[03/05/24 09:05:07 AM]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01/01/2050 12:00 AM]');
        Observer.Expect('2050 number 1', '[01/01/2050 12:00:00 AM]');
        Observer.Expect('2050 number 2', '[01/01/2050 12:00 AM]');
        Observer.Expect('2050 number 3', '[01/01/2050 12:00:00 AM]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure PropertyZz_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, in a report with FormatRegion = 'zz-ZZ', a region no culture has.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Zz", 0, '', 'TimeNumbers');
        Observer.Expect('morning number 0', '[ 9:05:07 AM]');
        Observer.Expect('morning number 1', '[ 9:05:07 AM]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[ 2:30:15 PM]');
        Observer.Expect('afternoon number 1', '[ 2:30:15.123 PM]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[12:00:00 AM]');
        Observer.Expect('midnight number 1', '[12:00:00 AM]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure PropertyZz_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, in a report with FormatRegion = 'zz-ZZ', a region no culture has.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Zz", 0, '', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C12/31/1949]');
        Observer.Expect('1949 number 1', '[C12/31/1949]');
        Observer.Expect('1949 number 2', '[12311949CD]');
        Observer.Expect('1949 number 3', '[C1949/12/31]');
        Observer.Expect('1949 number 4', '[December C31, 1949]');
        Observer.Expect('1949 number 5', '[C12311949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[Dec 31, 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C12/31/24]');
        Observer.Expect('2024 number 1', '[C12/31/24]');
        Observer.Expect('2024 number 2', '[123124CD]');
        Observer.Expect('2024 number 3', '[C24/12/31]');
        Observer.Expect('2024 number 4', '[December C31, 2024]');
        Observer.Expect('2024 number 5', '[C123124]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[Dec 31, 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C12/31/2050]');
        Observer.Expect('2050 number 1', '[C12/31/2050]');
        Observer.Expect('2050 number 2', '[12312050CD]');
        Observer.Expect('2050 number 3', '[C2050/12/31]');
        Observer.Expect('2050 number 4', '[December C31, 2050]');
        Observer.Expect('2050 number 5', '[C12312050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[Dec 31, 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[12/]');
        Observer.Expect('1949-12-31 length 8', '[12/31/19]');
        Observer.Expect('1949-12-31 length 9', '[12/31/194]');
        Observer.Expect('1949-12-31 length 10', '[12/31/1949]');
        Observer.Expect('1949-12-31 length 12', '[  12/31/1949]');
        Observer.Expect('1949-12-31 length -3', '[12/]');
        Observer.Expect('1949-12-31 length -12', '[12/31/1949]');
        Observer.Expect('2000-03-05 length 3', '[03/]');
        Observer.Expect('2000-03-05 length 8', '[03/05/00]');
        Observer.Expect('2000-03-05 length 9', '[ 03/05/00]');
        Observer.Expect('2000-03-05 length 10', '[  03/05/00]');
        Observer.Expect('2000-03-05 length 12', '[    03/05/00]');
        Observer.Expect('2000-03-05 length -3', '[03/]');
        Observer.Expect('2000-03-05 length -12', '[03/05/00]');
        Observer.Verify();
    end;

    [Test]
    procedure NoRegion_DateYears()
    // CLAIM: Format, StrSubstNo and GetFilter of a Date with the years 5 to 9999: two digits from 1950 to 2049, four digits before and after, in a report without a region, the control.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, '', 'DateYears');
        Observer.Expect('0005-03-05', '03/05/0005 03/05/0005 03/05/0005');
        Observer.Expect('0999-03-05', '03/05/0999 03/05/0999 03/05/0999');
        Observer.Expect('1000-03-05', '03/05/1000 03/05/1000 03/05/1000');
        Observer.Expect('1753-03-05', '03/05/1753 03/05/1753 03/05/1753');
        Observer.Expect('1899-12-31', '12/31/1899 12/31/1899 12/31/1899');
        Observer.Expect('1900-03-05', '03/05/1900 03/05/1900 03/05/1900');
        Observer.Expect('1949-12-31', '12/31/1949 12/31/1949 12/31/1949');
        Observer.Expect('1950-01-01', '01/01/50 01/01/50 01/01/50');
        Observer.Expect('1999-12-31', '12/31/99 12/31/99 12/31/99');
        Observer.Expect('2000-03-05', '03/05/00 03/05/00 03/05/00');
        Observer.Expect('2049-12-31', '12/31/49 12/31/49 12/31/49');
        Observer.Expect('2050-01-01', '01/01/2050 01/01/2050 01/01/2050');
        Observer.Expect('2100-03-05', '03/05/2100 03/05/2100 03/05/2100');
        Observer.Expect('9999-03-05', '03/05/9999 03/05/9999 03/05/9999');
        Observer.Verify();
    end;

    [Test]
    procedure NoRegion_DateTimeYears()
    // CLAIM: Format of a DateTime with the years 1753 to 9999, in a report without a region, the control.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, '', 'DateTimeYears');
        Observer.Expect('1753-03-05', '03/05/1753 09:05 AM');
        Observer.Expect('1899-12-31', '12/31/1899 09:05 AM');
        Observer.Expect('1900-03-05', '03/05/1900 09:05 AM');
        Observer.Expect('1949-12-31', '12/31/1949 09:05 AM');
        Observer.Expect('1950-01-01', '01/01/50 09:05 AM');
        Observer.Expect('1999-12-31', '12/31/99 09:05 AM');
        Observer.Expect('2000-03-05', '03/05/00 09:05 AM');
        Observer.Expect('2049-12-31', '12/31/49 09:05 AM');
        Observer.Expect('2050-01-01', '01/01/2050 09:05 AM');
        Observer.Expect('2100-03-05', '03/05/2100 09:05 AM');
        Observer.Expect('9999-03-05', '03/05/9999 09:05 AM');
        Observer.Verify();
    end;

    [Test]
    procedure NoRegion_DateNumbers()
    // CLAIM: Format of a Date of 1949, 2024 and 2050 with the format numbers 0 to 9, in a report without a region, the control.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, '', 'DateNumbers');
        Observer.Expect('1949 number 0', '[12/31/1949]');
        Observer.Expect('1949 number 1', '[12/31/1949]');
        Observer.Expect('1949 number 2', '[12311949D]');
        Observer.Expect('1949 number 3', '[1949/12/31]');
        Observer.Expect('1949 number 4', '[December 31, 1949]');
        Observer.Expect('1949 number 5', '[12311949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[Dec 31, 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[03/05/24]');
        Observer.Expect('2024 number 1', '[03/05/24]');
        Observer.Expect('2024 number 2', '[030524D]');
        Observer.Expect('2024 number 3', '[24/03/05]');
        Observer.Expect('2024 number 4', '[March 5, 2024]');
        Observer.Expect('2024 number 5', '[030524]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[Mar 5, 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01/01/2050]');
        Observer.Expect('2050 number 1', '[01/01/2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050/01/01]');
        Observer.Expect('2050 number 4', '[January 1, 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[Jan 1, 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure NoRegion_DateTimeNumbers()
    // CLAIM: Format of a DateTime of 1949, 2024 and 2050 with the format numbers 0 to 9, in a report without a region, the control.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, '', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[12/31/1949 11:59 PM]');
        Observer.Expect('1949 number 1', '[12/31/1949 11:59:59.123 PM]');
        Observer.Expect('1949 number 2', '[12/31/1949 11:59 PM]');
        Observer.Expect('1949 number 3', '[12/31/1949 11:59:59 PM]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[03/05/24 09:05 AM]');
        Observer.Expect('2024 number 1', '[03/05/24 09:05:07 AM]');
        Observer.Expect('2024 number 2', '[03/05/24 09:05 AM]');
        Observer.Expect('2024 number 3', '[03/05/24 09:05:07 AM]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01/01/2050 12:00 AM]');
        Observer.Expect('2050 number 1', '[01/01/2050 12:00:00 AM]');
        Observer.Expect('2050 number 2', '[01/01/2050 12:00 AM]');
        Observer.Expect('2050 number 3', '[01/01/2050 12:00:00 AM]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure NoRegion_TimeNumbers()
    // CLAIM: Format of a Time with the format numbers 0 to 9, in a report without a region, the control.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, '', 'TimeNumbers');
        Observer.Expect('morning number 0', '[ 9:05:07 AM]');
        Observer.Expect('morning number 1', '[ 9:05:07 AM]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[ 2:30:15 PM]');
        Observer.Expect('afternoon number 1', '[ 2:30:15.123 PM]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[12:00:00 AM]');
        Observer.Expect('midnight number 1', '[12:00:00 AM]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure NoRegion_ClosingDates()
    // CLAIM: Format of a closing date of 1949, 2024 and 2050 with the format numbers 0 to 9, and of a Date with a length, in a report without a region, the control.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, '', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C12/31/1949]');
        Observer.Expect('1949 number 1', '[C12/31/1949]');
        Observer.Expect('1949 number 2', '[12311949CD]');
        Observer.Expect('1949 number 3', '[C1949/12/31]');
        Observer.Expect('1949 number 4', '[December C31, 1949]');
        Observer.Expect('1949 number 5', '[C12311949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[Dec 31, 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C12/31/24]');
        Observer.Expect('2024 number 1', '[C12/31/24]');
        Observer.Expect('2024 number 2', '[123124CD]');
        Observer.Expect('2024 number 3', '[C24/12/31]');
        Observer.Expect('2024 number 4', '[December C31, 2024]');
        Observer.Expect('2024 number 5', '[C123124]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[Dec 31, 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C12/31/2050]');
        Observer.Expect('2050 number 1', '[C12/31/2050]');
        Observer.Expect('2050 number 2', '[12312050CD]');
        Observer.Expect('2050 number 3', '[C2050/12/31]');
        Observer.Expect('2050 number 4', '[December C31, 2050]');
        Observer.Expect('2050 number 5', '[C12312050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[Dec 31, 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[12/]');
        Observer.Expect('1949-12-31 length 8', '[12/31/19]');
        Observer.Expect('1949-12-31 length 9', '[12/31/194]');
        Observer.Expect('1949-12-31 length 10', '[12/31/1949]');
        Observer.Expect('1949-12-31 length 12', '[  12/31/1949]');
        Observer.Expect('1949-12-31 length -3', '[12/]');
        Observer.Expect('1949-12-31 length -12', '[12/31/1949]');
        Observer.Expect('2000-03-05 length 3', '[03/]');
        Observer.Expect('2000-03-05 length 8', '[03/05/00]');
        Observer.Expect('2000-03-05 length 9', '[ 03/05/00]');
        Observer.Expect('2000-03-05 length 10', '[  03/05/00]');
        Observer.Expect('2000-03-05 length 12', '[    03/05/00]');
        Observer.Expect('2000-03-05 length -3', '[03/]');
        Observer.Expect('2000-03-05 length -12', '[03/05/00]');
        Observer.Verify();
    end;

    [Test]
    procedure NoRegion_Columns()
    // CLAIM: the Date and the DateTime column of the SaveAs Xml dataset with the years 5 to 9999, without a region, the control.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveColumns(Observer, 0, '');
        Observer.Expect('0005-03-05', '3/5/0005#');
        Observer.Expect('0999-03-05', '3/5/0999#');
        Observer.Expect('1000-03-05', '3/5/1000#');
        Observer.Expect('1753-03-05', '3/5/1753#3/5/1753 9:05:07 AM');
        Observer.Expect('1899-12-31', '12/31/1899#12/31/1899 9:05:07 AM');
        Observer.Expect('1900-03-05', '3/5/1900#3/5/1900 9:05:07 AM');
        Observer.Expect('1949-12-31', '12/31/1949#12/31/1949 9:05:07 AM');
        Observer.Expect('1950-01-01', '1/1/1950#1/1/1950 9:05:07 AM');
        Observer.Expect('1999-12-31', '12/31/1999#12/31/1999 9:05:07 AM');
        Observer.Expect('2000-03-05', '3/5/2000#3/5/2000 9:05:07 AM');
        Observer.Expect('2049-12-31', '12/31/2049#12/31/2049 9:05:07 AM');
        Observer.Expect('2050-01-01', '1/1/2050#1/1/2050 9:05:07 AM');
        Observer.Expect('2100-03-05', '3/5/2100#3/5/2100 9:05:07 AM');
        Observer.Expect('9999-03-05', '3/5/9999#3/5/9999 9:05:07 AM');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deDE_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-DE', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '05.03.1949 # Date Field: 05.03.1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-05-03 1949-05-03 03.05.1949');
        Observer.Expect('2024-03-05 texts', '05.03.24 # Date Field: 05.03.24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 05.03.24');
        Observer.Expect('2031-03-05 texts', '05.03.31 # Date Field: 05.03.31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 05.03.31');
        Observer.Expect('2035-03-05 texts', '05.03.35 # Date Field: 05.03.35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 05.03.35');
        Observer.Expect('2038-12-13 texts', '13.12.38 # Date Field: 13.12.38 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 13.12.38');
        Observer.Expect('2039-03-05 texts', '05.03.39 # Date Field: 05.03.39 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 05.03.39');
        Observer.Expect('2049-03-05 texts', '05.03.49 # Date Field: 05.03.49 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 05.03.49');
        Observer.Expect('2050-03-05 texts', '05.03.2050 # Date Field: 05.03.2050 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-05-03 2050-05-03 03.05.2050');
        Observer.Expect('closing 2024 texts', 'C31.12.24 # Date Field: C31.12.24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 C31.12.24');
        Observer.Expect('closing 2035 texts', 'C31.12.35 # Date Field: C31.12.35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 C31.12.35');
        Observer.Expect('closing 1949 texts', 'C31.12.1949 # Date Field: C31.12.1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 C31.12.1949');
        Observer.Expect('range texts', '05.03.24..07.04.35 # Date Field: 05.03.24..07.04.35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 05.03.24..07.04.35');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deDE_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-DE', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '05.03.35 14:30 # DateTime Field: 05.03.35 14:30');
        Observer.Expect('DateTime minute read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '05.03.35 14:30:15,123 # DateTime Field: 05.03.35 14:30:15,123');
        Observer.Expect('DateTime milliseconds read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime half a second texts', '05.03.24 09:05:07,5 # DateTime Field: 05.03.24 09:05:07,5');
        Observer.Expect('DateTime half a second read back', 'Yes 2024-03-05');
        Observer.Expect('DateTime last second texts', '05.03.24 23:59:59 # DateTime Field: 05.03.24 23:59:59');
        Observer.Expect('DateTime last second read back', 'Yes 2024-03-05');
        Observer.Expect('Time second texts', '09:05:07 # Time Field: 09:05:07 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', '14:30:15,123 # Time Field: 14:30:15,123 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', '09:05:07,5 # Time Field: 09:05:07,5 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deDE_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, after CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-DE', 'Milliseconds');
        Observer.Expect('14:30:15.5', '14:30:15 # 14:30:15,5 # 143015.5T # 05.03.24 14:30 # 05.03.24 14:30:15,5 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05.03.24 14:30 # 05.03.24 14:30:15,12 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.05', '14:30:15 # 14:30:15,05 # 143015.05T # 05.03.24 14:30 # 05.03.24 14:30:15,05 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.007', '14:30:15 # 14:30:15,007 # 143015.007T # 05.03.24 14:30 # 05.03.24 14:30:15,007 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05.03.24 14:30 # 05.03.24 14:30:15,12 # 05.03.24 14:30:15');
        Observer.Expect('00:00:00.001', '00:00:00 # 00:00:00,001 # 000000.001T # 05.03.24 00:00 # 05.03.24 00:00:00,001 # 05.03.24 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deDE_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, after CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-DE', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 1', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 2', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 3', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 number 4', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 5', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 6', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 number 7', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 both ways number 0', 'true 1949-05-03 03.05.1949');
        Observer.Expect('1949 both ways number 1', 'true 1949-05-03 03.05.1949');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 05.03.1949');
        Observer.Expect('1949 both ways number 3', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 both ways number 4', 'true 1949-03-05 05.03.1949');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 05.03.1949');
        Observer.Expect('1949 both ways number 6', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 both ways number 7', 'true 1949-03-05 05.03.1949');
        Observer.Expect('2024 number 0', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 1', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 2', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 3', 'true 2005-03-24 24.03.05');
        Observer.Expect('2024 number 4', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 5', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 6', 'true 2005-03-24 24.03.05');
        Observer.Expect('2024 number 7', 'true 2024-03-05 05.03.24');
        Observer.Expect('2050 number 0', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 1', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 2', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 3', 'false 2020-02-02 02.02.20');
        Observer.Expect('2050 number 4', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 5', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 6', 'false 2020-02-02 02.02.20');
        Observer.Expect('2050 number 7', 'true 2050-12-31 31.12.2050');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 C31.12.24');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 C31.12.24');
        Observer.Expect('closing 2024 number 2', 'true 2024-12-31 31.12.24');
        Observer.Expect('closing 2024 number 3', 'true 2031-12-24 C24.12.31');
        Observer.Expect('closing 2024 number 4', 'true 2024-12-31 31.12.24');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 C31.12.24');
        Observer.Expect('closing 2024 number 6', 'true 2031-12-24 C24.12.31');
        Observer.Expect('closing 2024 number 7', 'true 2024-12-31 31.12.24');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enGB_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-GB', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '05/03/1949 # Date Field: 05/03/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-05-03 1949-05-03 03/05/1949');
        Observer.Expect('2024-03-05 texts', '05/03/24 # Date Field: 05/03/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 05/03/24');
        Observer.Expect('2031-03-05 texts', '05/03/31 # Date Field: 05/03/31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 05/03/31');
        Observer.Expect('2035-03-05 texts', '05/03/35 # Date Field: 05/03/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 05/03/35');
        Observer.Expect('2038-12-13 texts', '13/12/38 # Date Field: 13/12/38 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 13/12/38');
        Observer.Expect('2039-03-05 texts', '05/03/39 # Date Field: 05/03/39 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 05/03/39');
        Observer.Expect('2049-03-05 texts', '05/03/49 # Date Field: 05/03/49 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 05/03/49');
        Observer.Expect('2050-03-05 texts', '05/03/2050 # Date Field: 05/03/2050 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-05-03 2050-05-03 03/05/2050');
        Observer.Expect('closing 2024 texts', 'C31/12/24 # Date Field: C31/12/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 C31/12/24');
        Observer.Expect('closing 2035 texts', 'C31/12/35 # Date Field: C31/12/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 C31/12/35');
        Observer.Expect('closing 1949 texts', 'C31/12/1949 # Date Field: C31/12/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 C31/12/1949');
        Observer.Expect('range texts', '05/03/24..07/04/35 # Date Field: 05/03/24..07/04/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 05/03/24..07/04/35');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enGB_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-GB', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '05/03/35 14:30 # DateTime Field: 05/03/35 14:30');
        Observer.Expect('DateTime minute read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '05/03/35 14:30:15.123 # DateTime Field: 05/03/35 14:30:15.123');
        Observer.Expect('DateTime milliseconds read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime half a second texts', '05/03/24 09:05:07.5 # DateTime Field: 05/03/24 09:05:07.5');
        Observer.Expect('DateTime half a second read back', 'Yes 2024-03-05');
        Observer.Expect('DateTime last second texts', '05/03/24 23:59:59 # DateTime Field: 05/03/24 23:59:59');
        Observer.Expect('DateTime last second read back', 'Yes 2024-03-05');
        Observer.Expect('Time second texts', '09:05:07 # Time Field: 09:05:07 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', '14:30:15.123 # Time Field: 14:30:15.123 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', '09:05:07.5 # Time Field: 09:05:07.5 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enGB_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, after CurrReport.FormatRegion := 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-GB', 'Milliseconds');
        Observer.Expect('14:30:15.5', '14:30:15 # 14:30:15.5 # 143015.5T # 05/03/24 14:30 # 05/03/24 14:30:15.5 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15.12 # 143015.12T # 05/03/24 14:30 # 05/03/24 14:30:15.12 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.05', '14:30:15 # 14:30:15.05 # 143015.05T # 05/03/24 14:30 # 05/03/24 14:30:15.05 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.007', '14:30:15 # 14:30:15.007 # 143015.007T # 05/03/24 14:30 # 05/03/24 14:30:15.007 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15.12 # 143015.12T # 05/03/24 14:30 # 05/03/24 14:30:15.12 # 05/03/24 14:30:15');
        Observer.Expect('00:00:00.001', '00:00:00 # 00:00:00.001 # 000000.001T # 05/03/24 00:00 # 05/03/24 00:00:00.001 # 05/03/24 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enGB_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, after CurrReport.FormatRegion := 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-GB', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 1', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 2', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 4', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 5', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 7', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 both ways number 0', 'true 1949-05-03 03/05/1949');
        Observer.Expect('1949 both ways number 1', 'true 1949-05-03 03/05/1949');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 4', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 7', 'true 1949-03-05 05/03/1949');
        Observer.Expect('2024 number 0', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 1', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 2', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 3', 'true 2005-03-24 24/03/05');
        Observer.Expect('2024 number 4', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 5', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 6', 'true 2005-03-24 24/03/05');
        Observer.Expect('2024 number 7', 'true 2024-03-05 05/03/24');
        Observer.Expect('2050 number 0', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 1', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 2', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 4', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 5', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 7', 'true 2050-12-31 31/12/2050');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 2', 'true 2024-12-31 31/12/24');
        Observer.Expect('closing 2024 number 3', 'true 2031-12-24 C24/12/31');
        Observer.Expect('closing 2024 number 4', 'true 2024-12-31 31/12/24');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 6', 'true 2031-12-24 C24/12/31');
        Observer.Expect('closing 2024 number 7', 'true 2024-12-31 31/12/24');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frFR_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'fr-FR', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '05/03/1949 # Date Field: 05/03/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-05-03 1949-05-03 03/05/1949');
        Observer.Expect('2024-03-05 texts', '05/03/24 # Date Field: 05/03/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 05/03/24');
        Observer.Expect('2031-03-05 texts', '05/03/31 # Date Field: 05/03/31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 05/03/31');
        Observer.Expect('2035-03-05 texts', '05/03/35 # Date Field: 05/03/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 05/03/35');
        Observer.Expect('2038-12-13 texts', '13/12/38 # Date Field: 13/12/38 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 13/12/38');
        Observer.Expect('2039-03-05 texts', '05/03/39 # Date Field: 05/03/39 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 05/03/39');
        Observer.Expect('2049-03-05 texts', '05/03/49 # Date Field: 05/03/49 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 05/03/49');
        Observer.Expect('2050-03-05 texts', '05/03/2050 # Date Field: 05/03/2050 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-05-03 2050-05-03 03/05/2050');
        Observer.Expect('closing 2024 texts', 'C31/12/24 # Date Field: C31/12/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 C31/12/24');
        Observer.Expect('closing 2035 texts', 'C31/12/35 # Date Field: C31/12/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 C31/12/35');
        Observer.Expect('closing 1949 texts', 'C31/12/1949 # Date Field: C31/12/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 C31/12/1949');
        Observer.Expect('range texts', '05/03/24..07/04/35 # Date Field: 05/03/24..07/04/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 05/03/24..07/04/35');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frFR_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'fr-FR', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '05/03/35 14:30 # DateTime Field: 05/03/35 14:30');
        Observer.Expect('DateTime minute read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '05/03/35 14:30:15,123 # DateTime Field: 05/03/35 14:30:15,123');
        Observer.Expect('DateTime milliseconds read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime half a second texts', '05/03/24 09:05:07,5 # DateTime Field: 05/03/24 09:05:07,5');
        Observer.Expect('DateTime half a second read back', 'Yes 2024-03-05');
        Observer.Expect('DateTime last second texts', '05/03/24 23:59:59 # DateTime Field: 05/03/24 23:59:59');
        Observer.Expect('DateTime last second read back', 'Yes 2024-03-05');
        Observer.Expect('Time second texts', '09:05:07 # Time Field: 09:05:07 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', '14:30:15,123 # Time Field: 14:30:15,123 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', '09:05:07,5 # Time Field: 09:05:07,5 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frFR_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, after CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'fr-FR', 'Milliseconds');
        Observer.Expect('14:30:15.5', '14:30:15 # 14:30:15,5 # 143015.5T # 05/03/24 14:30 # 05/03/24 14:30:15,5 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05/03/24 14:30 # 05/03/24 14:30:15,12 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.05', '14:30:15 # 14:30:15,05 # 143015.05T # 05/03/24 14:30 # 05/03/24 14:30:15,05 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.007', '14:30:15 # 14:30:15,007 # 143015.007T # 05/03/24 14:30 # 05/03/24 14:30:15,007 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05/03/24 14:30 # 05/03/24 14:30:15,12 # 05/03/24 14:30:15');
        Observer.Expect('00:00:00.001', '00:00:00 # 00:00:00,001 # 000000.001T # 05/03/24 00:00 # 05/03/24 00:00:00,001 # 05/03/24 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frFR_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, after CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'fr-FR', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 1', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 2', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 4', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 5', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 7', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 both ways number 0', 'true 1949-05-03 03/05/1949');
        Observer.Expect('1949 both ways number 1', 'true 1949-05-03 03/05/1949');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 4', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 7', 'true 1949-03-05 05/03/1949');
        Observer.Expect('2024 number 0', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 1', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 2', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 3', 'true 2005-03-24 24/03/05');
        Observer.Expect('2024 number 4', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 5', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 6', 'true 2005-03-24 24/03/05');
        Observer.Expect('2024 number 7', 'true 2024-03-05 05/03/24');
        Observer.Expect('2050 number 0', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 1', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 2', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 4', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 5', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 7', 'true 2050-12-31 31/12/2050');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 2', 'true 2024-12-31 31/12/24');
        Observer.Expect('closing 2024 number 3', 'true 2031-12-24 C24/12/31');
        Observer.Expect('closing 2024 number 4', 'true 2024-12-31 31/12/24');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 6', 'true 2031-12-24 C24/12/31');
        Observer.Expect('closing 2024 number 7', 'true 2024-12-31 31/12/24');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_jaJP_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'ja-JP'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'ja-JP', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '1949/03/05 # Date Field: 1949/03/05 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-03-05 1949-03-05 1949/03/05');
        Observer.Expect('2024-03-05 texts', '24/03/05 # Date Field: 24/03/05 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 24/03/05');
        Observer.Expect('2031-03-05 texts', '31/03/05 # Date Field: 31/03/05 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 31/03/05');
        Observer.Expect('2035-03-05 texts', '35/03/05 # Date Field: 35/03/05 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 35/03/05');
        Observer.Expect('2038-12-13 texts', '38/12/13 # Date Field: 38/12/13 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 38/12/13');
        Observer.Expect('2039-03-05 texts', '39/03/05 # Date Field: 39/03/05 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 39/03/05');
        Observer.Expect('2049-03-05 texts', '49/03/05 # Date Field: 49/03/05 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 49/03/05');
        Observer.Expect('2050-03-05 texts', '2050/03/05 # Date Field: 2050/03/05 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-03-05 2050-03-05 2050/03/05');
        Observer.Expect('closing 2024 texts', 'C24/12/31 # Date Field: C24/12/31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 C24/12/31');
        Observer.Expect('closing 2035 texts', 'C35/12/31 # Date Field: C35/12/31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 C35/12/31');
        Observer.Expect('closing 1949 texts', 'C1949/12/31 # Date Field: C1949/12/31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 C1949/12/31');
        Observer.Expect('range texts', '24/03/05..35/04/07 # Date Field: 24/03/05..35/04/07 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 24/03/05..35/04/07');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_jaJP_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'ja-JP'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'ja-JP', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '35/03/05 14:30 # DateTime Field: 35/03/05 14:30');
        Observer.Expect('DateTime minute read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '35/03/05 14:30:15.123 # DateTime Field: 35/03/05 14:30:15.123');
        Observer.Expect('DateTime milliseconds read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime half a second texts', '24/03/05 09:05:07.5 # DateTime Field: 24/03/05 09:05:07.5');
        Observer.Expect('DateTime half a second read back', 'Yes 2024-03-05');
        Observer.Expect('DateTime last second texts', '24/03/05 23:59:59 # DateTime Field: 24/03/05 23:59:59');
        Observer.Expect('DateTime last second read back', 'Yes 2024-03-05');
        Observer.Expect('Time second texts', ' 9:05:07 # Time Field:  9:05:07 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', '14:30:15.123 # Time Field: 14:30:15.123 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', ' 9:05:07.5 # Time Field:  9:05:07.5 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_jaJP_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, after CurrReport.FormatRegion := 'ja-JP'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'ja-JP', 'Milliseconds');
        Observer.Expect('14:30:15.5', '14:30:15 # 14:30:15.5 # 143015.5T # 24/03/05 14:30 # 24/03/05 14:30:15.5 # 24/03/05 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15.12 # 143015.12T # 24/03/05 14:30 # 24/03/05 14:30:15.12 # 24/03/05 14:30:15');
        Observer.Expect('14:30:15.05', '14:30:15 # 14:30:15.05 # 143015.05T # 24/03/05 14:30 # 24/03/05 14:30:15.05 # 24/03/05 14:30:15');
        Observer.Expect('14:30:15.007', '14:30:15 # 14:30:15.007 # 143015.007T # 24/03/05 14:30 # 24/03/05 14:30:15.007 # 24/03/05 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15.12 # 143015.12T # 24/03/05 14:30 # 24/03/05 14:30:15.12 # 24/03/05 14:30:15');
        Observer.Expect('00:00:00.001', ' 0:00:00 #  0:00:00.001 # 000000.001T # 24/03/05 00:00 # 24/03/05 00:00:00.001 # 24/03/05 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_jaJP_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, after CurrReport.FormatRegion := 'ja-JP'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'ja-JP', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 1949/12/31');
        Observer.Expect('1949 number 1', 'true 1949-12-31 1949/12/31');
        Observer.Expect('1949 number 2', 'true 1949-12-31 1949/12/31');
        Observer.Expect('1949 number 3', 'true 1949-12-31 1949/12/31');
        Observer.Expect('1949 number 4', 'true 1949-12-31 1949/12/31');
        Observer.Expect('1949 number 5', 'true 1949-12-31 1949/12/31');
        Observer.Expect('1949 number 6', 'true 1949-12-31 1949/12/31');
        Observer.Expect('1949 number 7', 'true 1949-12-31 1949/12/31');
        Observer.Expect('1949 both ways number 0', 'true 1949-03-05 1949/03/05');
        Observer.Expect('1949 both ways number 1', 'true 1949-03-05 1949/03/05');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 1949/03/05');
        Observer.Expect('1949 both ways number 3', 'true 1949-03-05 1949/03/05');
        Observer.Expect('1949 both ways number 4', 'true 1949-03-05 1949/03/05');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 1949/03/05');
        Observer.Expect('1949 both ways number 6', 'true 1949-03-05 1949/03/05');
        Observer.Expect('1949 both ways number 7', 'true 1949-03-05 1949/03/05');
        Observer.Expect('2024 number 0', 'true 2024-03-05 24/03/05');
        Observer.Expect('2024 number 1', 'true 2024-03-05 24/03/05');
        Observer.Expect('2024 number 2', 'true 2024-03-05 24/03/05');
        Observer.Expect('2024 number 3', 'true 2024-03-05 24/03/05');
        Observer.Expect('2024 number 4', 'true 2024-03-05 24/03/05');
        Observer.Expect('2024 number 5', 'true 2024-03-05 24/03/05');
        Observer.Expect('2024 number 6', 'true 2024-03-05 24/03/05');
        Observer.Expect('2024 number 7', 'true 2024-03-05 24/03/05');
        Observer.Expect('2050 number 0', 'true 2050-12-31 2050/12/31');
        Observer.Expect('2050 number 1', 'true 2050-12-31 2050/12/31');
        Observer.Expect('2050 number 2', 'true 2050-12-31 2050/12/31');
        Observer.Expect('2050 number 3', 'true 2050-12-31 2050/12/31');
        Observer.Expect('2050 number 4', 'true 2050-12-31 2050/12/31');
        Observer.Expect('2050 number 5', 'true 2050-12-31 2050/12/31');
        Observer.Expect('2050 number 6', 'true 2050-12-31 2050/12/31');
        Observer.Expect('2050 number 7', 'true 2050-12-31 2050/12/31');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 C24/12/31');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 C24/12/31');
        Observer.Expect('closing 2024 number 2', 'false 2020-02-02 20/02/02');
        Observer.Expect('closing 2024 number 3', 'true 2024-12-31 C24/12/31');
        Observer.Expect('closing 2024 number 4', 'true 2024-12-31 24/12/31');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 C24/12/31');
        Observer.Expect('closing 2024 number 6', 'true 2024-12-31 C24/12/31');
        Observer.Expect('closing 2024 number 7', 'true 2024-12-31 24/12/31');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_daDK_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'da-DK'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'da-DK', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '05-03-1949 # Date Field: 05-03-1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-05-03 1949-05-03 03-05-1949');
        Observer.Expect('2024-03-05 texts', '05-03-24 # Date Field: 05-03-24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 05-03-24');
        Observer.Expect('2031-03-05 texts', '05-03-31 # Date Field: 05-03-31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 05-03-31');
        Observer.Expect('2035-03-05 texts', '05-03-35 # Date Field: 05-03-35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 05-03-35');
        Observer.Expect('2038-12-13 texts', '13-12-38 # Date Field: 13-12-38 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 13-12-38');
        Observer.Expect('2039-03-05 texts', '05-03-39 # Date Field: 05-03-39 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 05-03-39');
        Observer.Expect('2049-03-05 texts', '05-03-49 # Date Field: 05-03-49 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 05-03-49');
        Observer.Expect('2050-03-05 texts', '05-03-2050 # Date Field: 05-03-2050 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-05-03 2050-05-03 03-05-2050');
        Observer.Expect('closing 2024 texts', 'C31-12-24 # Date Field: C31-12-24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 C31-12-24');
        Observer.Expect('closing 2035 texts', 'C31-12-35 # Date Field: C31-12-35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 C31-12-35');
        Observer.Expect('closing 1949 texts', 'C31-12-1949 # Date Field: C31-12-1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 C31-12-1949');
        Observer.Expect('range texts', '05-03-24..07-04-35 # Date Field: 05-03-24..07-04-35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 05-03-24..07-04-35');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_daDK_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'da-DK'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'da-DK', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '05-03-35 14:30 # DateTime Field: 05-03-35 14:30');
        Observer.Expect('DateTime minute read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '05-03-35 14:30:15,123 # DateTime Field: 05-03-35 14:30:15,123');
        Observer.Expect('DateTime milliseconds read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime half a second texts', '05-03-24 09:05:07,5 # DateTime Field: 05-03-24 09:05:07,5');
        Observer.Expect('DateTime half a second read back', 'Yes 2024-03-05');
        Observer.Expect('DateTime last second texts', '05-03-24 23:59:59 # DateTime Field: 05-03-24 23:59:59');
        Observer.Expect('DateTime last second read back', 'Yes 2024-03-05');
        Observer.Expect('Time second texts', '09:05:07 # Time Field: 09:05:07 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', '14:30:15,123 # Time Field: 14:30:15,123 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', '09:05:07,5 # Time Field: 09:05:07,5 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_daDK_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, after CurrReport.FormatRegion := 'da-DK'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'da-DK', 'Milliseconds');
        Observer.Expect('14:30:15.5', '14:30:15 # 14:30:15,5 # 143015.5T # 05-03-24 14:30 # 05-03-24 14:30:15,5 # 05-03-24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05-03-24 14:30 # 05-03-24 14:30:15,12 # 05-03-24 14:30:15');
        Observer.Expect('14:30:15.05', '14:30:15 # 14:30:15,05 # 143015.05T # 05-03-24 14:30 # 05-03-24 14:30:15,05 # 05-03-24 14:30:15');
        Observer.Expect('14:30:15.007', '14:30:15 # 14:30:15,007 # 143015.007T # 05-03-24 14:30 # 05-03-24 14:30:15,007 # 05-03-24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05-03-24 14:30 # 05-03-24 14:30:15,12 # 05-03-24 14:30:15');
        Observer.Expect('00:00:00.001', '00:00:00 # 00:00:00,001 # 000000.001T # 05-03-24 00:00 # 05-03-24 00:00:00,001 # 05-03-24 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_daDK_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, after CurrReport.FormatRegion := 'da-DK'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'da-DK', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 31-12-1949');
        Observer.Expect('1949 number 1', 'true 1949-12-31 31-12-1949');
        Observer.Expect('1949 number 2', 'true 1949-12-31 31-12-1949');
        Observer.Expect('1949 number 3', 'true 1949-12-31 31-12-1949');
        Observer.Expect('1949 number 4', 'true 1949-12-31 31-12-1949');
        Observer.Expect('1949 number 5', 'true 1949-12-31 31-12-1949');
        Observer.Expect('1949 number 6', 'false 2020-02-02 02-02-20');
        Observer.Expect('1949 number 7', 'true 1949-12-31 31-12-1949');
        Observer.Expect('1949 both ways number 0', 'true 1949-05-03 03-05-1949');
        Observer.Expect('1949 both ways number 1', 'true 1949-05-03 03-05-1949');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 05-03-1949');
        Observer.Expect('1949 both ways number 3', 'true 1949-03-05 05-03-1949');
        Observer.Expect('1949 both ways number 4', 'true 1949-03-05 05-03-1949');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 05-03-1949');
        Observer.Expect('1949 both ways number 6', 'false 2020-02-02 02-02-20');
        Observer.Expect('1949 both ways number 7', 'true 1949-03-05 05-03-1949');
        Observer.Expect('2024 number 0', 'true 2024-03-05 05-03-24');
        Observer.Expect('2024 number 1', 'true 2024-03-05 05-03-24');
        Observer.Expect('2024 number 2', 'true 2024-03-05 05-03-24');
        Observer.Expect('2024 number 3', 'true 2005-03-24 24-03-05');
        Observer.Expect('2024 number 4', 'true 2024-03-05 05-03-24');
        Observer.Expect('2024 number 5', 'true 2024-03-05 05-03-24');
        Observer.Expect('2024 number 6', 'true 2005-03-24 24-03-05');
        Observer.Expect('2024 number 7', 'true 2024-03-05 05-03-24');
        Observer.Expect('2050 number 0', 'true 2050-12-31 31-12-2050');
        Observer.Expect('2050 number 1', 'true 2050-12-31 31-12-2050');
        Observer.Expect('2050 number 2', 'true 2050-12-31 31-12-2050');
        Observer.Expect('2050 number 3', 'true 2050-12-31 31-12-2050');
        Observer.Expect('2050 number 4', 'true 2050-12-31 31-12-2050');
        Observer.Expect('2050 number 5', 'true 2050-12-31 31-12-2050');
        Observer.Expect('2050 number 6', 'false 2020-02-02 02-02-20');
        Observer.Expect('2050 number 7', 'true 2050-12-31 31-12-2050');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 C31-12-24');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 C31-12-24');
        Observer.Expect('closing 2024 number 2', 'true 2024-12-31 31-12-24');
        Observer.Expect('closing 2024 number 3', 'true 2031-12-24 C24-12-31');
        Observer.Expect('closing 2024 number 4', 'true 2024-12-31 31-12-24');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 C31-12-24');
        Observer.Expect('closing 2024 number 6', 'true 2031-12-24 C24-12-31');
        Observer.Expect('closing 2024 number 7', 'true 2024-12-31 31-12-24');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlNL_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'nl-NL'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nl-NL', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '05-03-1949 # Date Field: 05-03-1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-05-03 1949-05-03 03-05-1949');
        Observer.Expect('2024-03-05 texts', '05-03-24 # Date Field: 05-03-24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 05-03-24');
        Observer.Expect('2031-03-05 texts', '05-03-31 # Date Field: 05-03-31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 05-03-31');
        Observer.Expect('2035-03-05 texts', '05-03-35 # Date Field: 05-03-35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 05-03-35');
        Observer.Expect('2038-12-13 texts', '13-12-38 # Date Field: 13-12-38 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 13-12-38');
        Observer.Expect('2039-03-05 texts', '05-03-39 # Date Field: 05-03-39 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 05-03-39');
        Observer.Expect('2049-03-05 texts', '05-03-49 # Date Field: 05-03-49 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 05-03-49');
        Observer.Expect('2050-03-05 texts', '05-03-2050 # Date Field: 05-03-2050 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-05-03 2050-05-03 03-05-2050');
        Observer.Expect('closing 2024 texts', 'C31-12-24 # Date Field: C31-12-24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 C31-12-24');
        Observer.Expect('closing 2035 texts', 'C31-12-35 # Date Field: C31-12-35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 C31-12-35');
        Observer.Expect('closing 1949 texts', 'C31-12-1949 # Date Field: C31-12-1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 C31-12-1949');
        Observer.Expect('range texts', '05-03-24..07-04-35 # Date Field: 05-03-24..07-04-35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 05-03-24..07-04-35');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlNL_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'nl-NL'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nl-NL', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '05-03-35 14:30 # DateTime Field: 05-03-35 14:30');
        Observer.Expect('DateTime minute read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '05-03-35 14:30:15,123 # DateTime Field: 05-03-35 14:30:15,123');
        Observer.Expect('DateTime milliseconds read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime half a second texts', '05-03-24 09:05:07,5 # DateTime Field: 05-03-24 09:05:07,5');
        Observer.Expect('DateTime half a second read back', 'Yes 2024-03-05');
        Observer.Expect('DateTime last second texts', '05-03-24 23:59:59 # DateTime Field: 05-03-24 23:59:59');
        Observer.Expect('DateTime last second read back', 'Yes 2024-03-05');
        Observer.Expect('Time second texts', '09:05:07 # Time Field: 09:05:07 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', '14:30:15,123 # Time Field: 14:30:15,123 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', '09:05:07,5 # Time Field: 09:05:07,5 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlNL_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, after CurrReport.FormatRegion := 'nl-NL'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nl-NL', 'Milliseconds');
        Observer.Expect('14:30:15.5', '14:30:15 # 14:30:15,5 # 143015.5T # 05-03-24 14:30 # 05-03-24 14:30:15,5 # 05-03-24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05-03-24 14:30 # 05-03-24 14:30:15,12 # 05-03-24 14:30:15');
        Observer.Expect('14:30:15.05', '14:30:15 # 14:30:15,05 # 143015.05T # 05-03-24 14:30 # 05-03-24 14:30:15,05 # 05-03-24 14:30:15');
        Observer.Expect('14:30:15.007', '14:30:15 # 14:30:15,007 # 143015.007T # 05-03-24 14:30 # 05-03-24 14:30:15,007 # 05-03-24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05-03-24 14:30 # 05-03-24 14:30:15,12 # 05-03-24 14:30:15');
        Observer.Expect('00:00:00.001', '00:00:00 # 00:00:00,001 # 000000.001T # 05-03-24 00:00 # 05-03-24 00:00:00,001 # 05-03-24 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlNL_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, after CurrReport.FormatRegion := 'nl-NL'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nl-NL', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 31-12-1949');
        Observer.Expect('1949 number 1', 'true 1949-12-31 31-12-1949');
        Observer.Expect('1949 number 2', 'true 1949-12-31 31-12-1949');
        Observer.Expect('1949 number 3', 'true 1949-12-31 31-12-1949');
        Observer.Expect('1949 number 4', 'true 1949-12-31 31-12-1949');
        Observer.Expect('1949 number 5', 'true 1949-12-31 31-12-1949');
        Observer.Expect('1949 number 6', 'false 2020-02-02 02-02-20');
        Observer.Expect('1949 number 7', 'true 1949-12-31 31-12-1949');
        Observer.Expect('1949 both ways number 0', 'true 1949-05-03 03-05-1949');
        Observer.Expect('1949 both ways number 1', 'true 1949-05-03 03-05-1949');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 05-03-1949');
        Observer.Expect('1949 both ways number 3', 'true 1949-03-05 05-03-1949');
        Observer.Expect('1949 both ways number 4', 'true 1949-03-05 05-03-1949');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 05-03-1949');
        Observer.Expect('1949 both ways number 6', 'false 2020-02-02 02-02-20');
        Observer.Expect('1949 both ways number 7', 'true 1949-03-05 05-03-1949');
        Observer.Expect('2024 number 0', 'true 2024-03-05 05-03-24');
        Observer.Expect('2024 number 1', 'true 2024-03-05 05-03-24');
        Observer.Expect('2024 number 2', 'true 2024-03-05 05-03-24');
        Observer.Expect('2024 number 3', 'true 2005-03-24 24-03-05');
        Observer.Expect('2024 number 4', 'true 2024-03-05 05-03-24');
        Observer.Expect('2024 number 5', 'true 2024-03-05 05-03-24');
        Observer.Expect('2024 number 6', 'true 2005-03-24 24-03-05');
        Observer.Expect('2024 number 7', 'true 2024-03-05 05-03-24');
        Observer.Expect('2050 number 0', 'true 2050-12-31 31-12-2050');
        Observer.Expect('2050 number 1', 'true 2050-12-31 31-12-2050');
        Observer.Expect('2050 number 2', 'true 2050-12-31 31-12-2050');
        Observer.Expect('2050 number 3', 'true 2050-12-31 31-12-2050');
        Observer.Expect('2050 number 4', 'true 2050-12-31 31-12-2050');
        Observer.Expect('2050 number 5', 'true 2050-12-31 31-12-2050');
        Observer.Expect('2050 number 6', 'false 2020-02-02 02-02-20');
        Observer.Expect('2050 number 7', 'true 2050-12-31 31-12-2050');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 C31-12-24');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 C31-12-24');
        Observer.Expect('closing 2024 number 2', 'true 2024-12-31 31-12-24');
        Observer.Expect('closing 2024 number 3', 'true 2031-12-24 C24-12-31');
        Observer.Expect('closing 2024 number 4', 'true 2024-12-31 31-12-24');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 C31-12-24');
        Observer.Expect('closing 2024 number 6', 'true 2031-12-24 C24-12-31');
        Observer.Expect('closing 2024 number 7', 'true 2024-12-31 31-12-24');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deCH_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'de-CH'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-CH', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '05.03.1949 # Date Field: 05.03.1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-05-03 1949-05-03 03.05.1949');
        Observer.Expect('2024-03-05 texts', '05.03.24 # Date Field: 05.03.24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 05.03.24');
        Observer.Expect('2031-03-05 texts', '05.03.31 # Date Field: 05.03.31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 05.03.31');
        Observer.Expect('2035-03-05 texts', '05.03.35 # Date Field: 05.03.35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 05.03.35');
        Observer.Expect('2038-12-13 texts', '13.12.38 # Date Field: 13.12.38 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 13.12.38');
        Observer.Expect('2039-03-05 texts', '05.03.39 # Date Field: 05.03.39 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 05.03.39');
        Observer.Expect('2049-03-05 texts', '05.03.49 # Date Field: 05.03.49 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 05.03.49');
        Observer.Expect('2050-03-05 texts', '05.03.2050 # Date Field: 05.03.2050 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-05-03 2050-05-03 03.05.2050');
        Observer.Expect('closing 2024 texts', 'C31.12.24 # Date Field: C31.12.24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 C31.12.24');
        Observer.Expect('closing 2035 texts', 'C31.12.35 # Date Field: C31.12.35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 C31.12.35');
        Observer.Expect('closing 1949 texts', 'C31.12.1949 # Date Field: C31.12.1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 C31.12.1949');
        Observer.Expect('range texts', '05.03.24..07.04.35 # Date Field: 05.03.24..07.04.35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 05.03.24..07.04.35');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deCH_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'de-CH'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-CH', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '05.03.35 14:30 # DateTime Field: 05.03.35 14:30');
        Observer.Expect('DateTime minute read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '05.03.35 14:30:15.123 # DateTime Field: 05.03.35 14:30:15.123');
        Observer.Expect('DateTime milliseconds read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime half a second texts', '05.03.24 09:05:07.5 # DateTime Field: 05.03.24 09:05:07.5');
        Observer.Expect('DateTime half a second read back', 'Yes 2024-03-05');
        Observer.Expect('DateTime last second texts', '05.03.24 23:59:59 # DateTime Field: 05.03.24 23:59:59');
        Observer.Expect('DateTime last second read back', 'Yes 2024-03-05');
        Observer.Expect('Time second texts', '09:05:07 # Time Field: 09:05:07 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', '14:30:15.123 # Time Field: 14:30:15.123 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', '09:05:07.5 # Time Field: 09:05:07.5 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deCH_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, after CurrReport.FormatRegion := 'de-CH'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-CH', 'Milliseconds');
        Observer.Expect('14:30:15.5', '14:30:15 # 14:30:15.5 # 143015.5T # 05.03.24 14:30 # 05.03.24 14:30:15.5 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15.12 # 143015.12T # 05.03.24 14:30 # 05.03.24 14:30:15.12 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.05', '14:30:15 # 14:30:15.05 # 143015.05T # 05.03.24 14:30 # 05.03.24 14:30:15.05 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.007', '14:30:15 # 14:30:15.007 # 143015.007T # 05.03.24 14:30 # 05.03.24 14:30:15.007 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15.12 # 143015.12T # 05.03.24 14:30 # 05.03.24 14:30:15.12 # 05.03.24 14:30:15');
        Observer.Expect('00:00:00.001', '00:00:00 # 00:00:00.001 # 000000.001T # 05.03.24 00:00 # 05.03.24 00:00:00.001 # 05.03.24 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deCH_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, after CurrReport.FormatRegion := 'de-CH'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-CH', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 1', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 2', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 3', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 number 4', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 5', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 6', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 number 7', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 both ways number 0', 'true 1949-05-03 03.05.1949');
        Observer.Expect('1949 both ways number 1', 'true 1949-05-03 03.05.1949');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 05.03.1949');
        Observer.Expect('1949 both ways number 3', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 both ways number 4', 'true 1949-03-05 05.03.1949');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 05.03.1949');
        Observer.Expect('1949 both ways number 6', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 both ways number 7', 'true 1949-03-05 05.03.1949');
        Observer.Expect('2024 number 0', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 1', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 2', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 3', 'true 2005-03-24 24.03.05');
        Observer.Expect('2024 number 4', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 5', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 6', 'true 2005-03-24 24.03.05');
        Observer.Expect('2024 number 7', 'true 2024-03-05 05.03.24');
        Observer.Expect('2050 number 0', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 1', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 2', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 3', 'false 2020-02-02 02.02.20');
        Observer.Expect('2050 number 4', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 5', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 6', 'false 2020-02-02 02.02.20');
        Observer.Expect('2050 number 7', 'true 2050-12-31 31.12.2050');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 C31.12.24');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 C31.12.24');
        Observer.Expect('closing 2024 number 2', 'true 2024-12-31 31.12.24');
        Observer.Expect('closing 2024 number 3', 'true 2031-12-24 C24.12.31');
        Observer.Expect('closing 2024 number 4', 'true 2024-12-31 31.12.24');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 C31.12.24');
        Observer.Expect('closing 2024 number 6', 'true 2031-12-24 C24.12.31');
        Observer.Expect('closing 2024 number 7', 'true 2024-12-31 31.12.24');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_itIT_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'it-IT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'it-IT', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '05/03/1949 # Date Field: 05/03/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-05-03 1949-05-03 03/05/1949');
        Observer.Expect('2024-03-05 texts', '05/03/24 # Date Field: 05/03/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 05/03/24');
        Observer.Expect('2031-03-05 texts', '05/03/31 # Date Field: 05/03/31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 05/03/31');
        Observer.Expect('2035-03-05 texts', '05/03/35 # Date Field: 05/03/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 05/03/35');
        Observer.Expect('2038-12-13 texts', '13/12/38 # Date Field: 13/12/38 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 13/12/38');
        Observer.Expect('2039-03-05 texts', '05/03/39 # Date Field: 05/03/39 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 05/03/39');
        Observer.Expect('2049-03-05 texts', '05/03/49 # Date Field: 05/03/49 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 05/03/49');
        Observer.Expect('2050-03-05 texts', '05/03/2050 # Date Field: 05/03/2050 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-05-03 2050-05-03 03/05/2050');
        Observer.Expect('closing 2024 texts', 'C31/12/24 # Date Field: C31/12/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 C31/12/24');
        Observer.Expect('closing 2035 texts', 'C31/12/35 # Date Field: C31/12/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 C31/12/35');
        Observer.Expect('closing 1949 texts', 'C31/12/1949 # Date Field: C31/12/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 C31/12/1949');
        Observer.Expect('range texts', '05/03/24..07/04/35 # Date Field: 05/03/24..07/04/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 05/03/24..07/04/35');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_itIT_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'it-IT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'it-IT', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '05/03/35 14:30 # DateTime Field: 05/03/35 14:30');
        Observer.Expect('DateTime minute read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '05/03/35 14:30:15,123 # DateTime Field: 05/03/35 14:30:15,123');
        Observer.Expect('DateTime milliseconds read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime half a second texts', '05/03/24 09:05:07,5 # DateTime Field: 05/03/24 09:05:07,5');
        Observer.Expect('DateTime half a second read back', 'Yes 2024-03-05');
        Observer.Expect('DateTime last second texts', '05/03/24 23:59:59 # DateTime Field: 05/03/24 23:59:59');
        Observer.Expect('DateTime last second read back', 'Yes 2024-03-05');
        Observer.Expect('Time second texts', '09:05:07 # Time Field: 09:05:07 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', '14:30:15,123 # Time Field: 14:30:15,123 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', '09:05:07,5 # Time Field: 09:05:07,5 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_itIT_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, after CurrReport.FormatRegion := 'it-IT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'it-IT', 'Milliseconds');
        Observer.Expect('14:30:15.5', '14:30:15 # 14:30:15,5 # 143015.5T # 05/03/24 14:30 # 05/03/24 14:30:15,5 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05/03/24 14:30 # 05/03/24 14:30:15,12 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.05', '14:30:15 # 14:30:15,05 # 143015.05T # 05/03/24 14:30 # 05/03/24 14:30:15,05 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.007', '14:30:15 # 14:30:15,007 # 143015.007T # 05/03/24 14:30 # 05/03/24 14:30:15,007 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05/03/24 14:30 # 05/03/24 14:30:15,12 # 05/03/24 14:30:15');
        Observer.Expect('00:00:00.001', '00:00:00 # 00:00:00,001 # 000000.001T # 05/03/24 00:00 # 05/03/24 00:00:00,001 # 05/03/24 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_itIT_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, after CurrReport.FormatRegion := 'it-IT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'it-IT', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 1', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 2', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 4', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 5', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 7', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 both ways number 0', 'true 1949-05-03 03/05/1949');
        Observer.Expect('1949 both ways number 1', 'true 1949-05-03 03/05/1949');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 4', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 7', 'true 1949-03-05 05/03/1949');
        Observer.Expect('2024 number 0', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 1', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 2', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 3', 'true 2005-03-24 24/03/05');
        Observer.Expect('2024 number 4', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 5', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 6', 'true 2005-03-24 24/03/05');
        Observer.Expect('2024 number 7', 'true 2024-03-05 05/03/24');
        Observer.Expect('2050 number 0', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 1', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 2', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 4', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 5', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 7', 'true 2050-12-31 31/12/2050');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 2', 'true 2024-12-31 31/12/24');
        Observer.Expect('closing 2024 number 3', 'true 2031-12-24 C24/12/31');
        Observer.Expect('closing 2024 number 4', 'true 2024-12-31 31/12/24');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 6', 'true 2031-12-24 C24/12/31');
        Observer.Expect('closing 2024 number 7', 'true 2024-12-31 31/12/24');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esES_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'es-ES'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'es-ES', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '05/03/1949 # Date Field: 05/03/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-05-03 1949-05-03 03/05/1949');
        Observer.Expect('2024-03-05 texts', '05/03/24 # Date Field: 05/03/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 05/03/24');
        Observer.Expect('2031-03-05 texts', '05/03/31 # Date Field: 05/03/31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 05/03/31');
        Observer.Expect('2035-03-05 texts', '05/03/35 # Date Field: 05/03/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 05/03/35');
        Observer.Expect('2038-12-13 texts', '13/12/38 # Date Field: 13/12/38 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 13/12/38');
        Observer.Expect('2039-03-05 texts', '05/03/39 # Date Field: 05/03/39 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 05/03/39');
        Observer.Expect('2049-03-05 texts', '05/03/49 # Date Field: 05/03/49 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 05/03/49');
        Observer.Expect('2050-03-05 texts', '05/03/2050 # Date Field: 05/03/2050 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-05-03 2050-05-03 03/05/2050');
        Observer.Expect('closing 2024 texts', 'C31/12/24 # Date Field: C31/12/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 C31/12/24');
        Observer.Expect('closing 2035 texts', 'C31/12/35 # Date Field: C31/12/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 C31/12/35');
        Observer.Expect('closing 1949 texts', 'C31/12/1949 # Date Field: C31/12/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 C31/12/1949');
        Observer.Expect('range texts', '05/03/24..07/04/35 # Date Field: 05/03/24..07/04/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 05/03/24..07/04/35');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esES_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'es-ES'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'es-ES', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '05/03/35 14:30 # DateTime Field: 05/03/35 14:30');
        Observer.Expect('DateTime minute read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '05/03/35 14:30:15,123 # DateTime Field: 05/03/35 14:30:15,123');
        Observer.Expect('DateTime milliseconds read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime half a second texts', '05/03/24 09:05:07,5 # DateTime Field: 05/03/24 09:05:07,5');
        Observer.Expect('DateTime half a second read back', 'Yes 2024-03-05');
        Observer.Expect('DateTime last second texts', '05/03/24 23:59:59 # DateTime Field: 05/03/24 23:59:59');
        Observer.Expect('DateTime last second read back', 'Yes 2024-03-05');
        Observer.Expect('Time second texts', ' 9:05:07 # Time Field:  9:05:07 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', '14:30:15,123 # Time Field: 14:30:15,123 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', ' 9:05:07,5 # Time Field:  9:05:07,5 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esES_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, after CurrReport.FormatRegion := 'es-ES'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'es-ES', 'Milliseconds');
        Observer.Expect('14:30:15.5', '14:30:15 # 14:30:15,5 # 143015.5T # 05/03/24 14:30 # 05/03/24 14:30:15,5 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05/03/24 14:30 # 05/03/24 14:30:15,12 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.05', '14:30:15 # 14:30:15,05 # 143015.05T # 05/03/24 14:30 # 05/03/24 14:30:15,05 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.007', '14:30:15 # 14:30:15,007 # 143015.007T # 05/03/24 14:30 # 05/03/24 14:30:15,007 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05/03/24 14:30 # 05/03/24 14:30:15,12 # 05/03/24 14:30:15');
        Observer.Expect('00:00:00.001', ' 0:00:00 #  0:00:00,001 # 000000.001T # 05/03/24 00:00 # 05/03/24 00:00:00,001 # 05/03/24 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esES_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, after CurrReport.FormatRegion := 'es-ES'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'es-ES', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 1', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 2', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 5', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 0', 'true 1949-05-03 03/05/1949');
        Observer.Expect('1949 both ways number 1', 'true 1949-05-03 03/05/1949');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('2024 number 0', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 1', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 2', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 3', 'true 2005-03-24 24/03/05');
        Observer.Expect('2024 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('2024 number 5', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 6', 'true 2005-03-24 24/03/05');
        Observer.Expect('2024 number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 0', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 1', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 2', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 5', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 2', 'true 2024-12-31 31/12/24');
        Observer.Expect('closing 2024 number 3', 'true 2031-12-24 C24/12/31');
        Observer.Expect('closing 2024 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 6', 'true 2031-12-24 C24/12/31');
        Observer.Expect('closing 2024 number 7', 'false 2020-02-02 02/02/20');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_svSE_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'sv-SE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'sv-SE', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '1949-03-05 # Date Field: 1949-03-05 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-03-05 1949-03-05 1949-03-05');
        Observer.Expect('2024-03-05 texts', '24-03-05 # Date Field: 24-03-05 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 24-03-05');
        Observer.Expect('2031-03-05 texts', '31-03-05 # Date Field: 31-03-05 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 31-03-05');
        Observer.Expect('2035-03-05 texts', '35-03-05 # Date Field: 35-03-05 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 35-03-05');
        Observer.Expect('2038-12-13 texts', '38-12-13 # Date Field: 38-12-13 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 38-12-13');
        Observer.Expect('2039-03-05 texts', '39-03-05 # Date Field: 39-03-05 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 39-03-05');
        Observer.Expect('2049-03-05 texts', '49-03-05 # Date Field: 49-03-05 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 49-03-05');
        Observer.Expect('2050-03-05 texts', '2050-03-05 # Date Field: 2050-03-05 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-03-05 2050-03-05 2050-03-05');
        Observer.Expect('closing 2024 texts', 'C24-12-31 # Date Field: C24-12-31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 C24-12-31');
        Observer.Expect('closing 2035 texts', 'C35-12-31 # Date Field: C35-12-31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 C35-12-31');
        Observer.Expect('closing 1949 texts', 'C1949-12-31 # Date Field: C1949-12-31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 C1949-12-31');
        Observer.Expect('range texts', '24-03-05..35-04-07 # Date Field: 24-03-05..35-04-07 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 24-03-05..35-04-07');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_svSE_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'sv-SE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'sv-SE', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '35-03-05 14:30 # DateTime Field: 35-03-05 14:30');
        Observer.Expect('DateTime minute read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '35-03-05 14:30:15,123 # DateTime Field: 35-03-05 14:30:15,123');
        Observer.Expect('DateTime milliseconds read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime half a second texts', '24-03-05 09:05:07,5 # DateTime Field: 24-03-05 09:05:07,5');
        Observer.Expect('DateTime half a second read back', 'Yes 2024-03-05');
        Observer.Expect('DateTime last second texts', '24-03-05 23:59:59 # DateTime Field: 24-03-05 23:59:59');
        Observer.Expect('DateTime last second read back', 'Yes 2024-03-05');
        Observer.Expect('Time second texts', '09:05:07 # Time Field: 09:05:07 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', '14:30:15,123 # Time Field: 14:30:15,123 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', '09:05:07,5 # Time Field: 09:05:07,5 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_svSE_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, after CurrReport.FormatRegion := 'sv-SE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'sv-SE', 'Milliseconds');
        Observer.Expect('14:30:15.5', '14:30:15 # 14:30:15,5 # 143015.5T # 24-03-05 14:30 # 24-03-05 14:30:15,5 # 24-03-05 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 24-03-05 14:30 # 24-03-05 14:30:15,12 # 24-03-05 14:30:15');
        Observer.Expect('14:30:15.05', '14:30:15 # 14:30:15,05 # 143015.05T # 24-03-05 14:30 # 24-03-05 14:30:15,05 # 24-03-05 14:30:15');
        Observer.Expect('14:30:15.007', '14:30:15 # 14:30:15,007 # 143015.007T # 24-03-05 14:30 # 24-03-05 14:30:15,007 # 24-03-05 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 24-03-05 14:30 # 24-03-05 14:30:15,12 # 24-03-05 14:30:15');
        Observer.Expect('00:00:00.001', '00:00:00 # 00:00:00,001 # 000000.001T # 24-03-05 00:00 # 24-03-05 00:00:00,001 # 24-03-05 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_svSE_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, after CurrReport.FormatRegion := 'sv-SE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'sv-SE', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 1949-12-31');
        Observer.Expect('1949 number 1', 'true 1949-12-31 1949-12-31');
        Observer.Expect('1949 number 2', 'true 1949-12-31 1949-12-31');
        Observer.Expect('1949 number 3', 'true 1949-12-31 1949-12-31');
        Observer.Expect('1949 number 4', 'false 2020-02-02 20-02-02');
        Observer.Expect('1949 number 5', 'true 1949-12-31 1949-12-31');
        Observer.Expect('1949 number 6', 'true 1949-12-31 1949-12-31');
        Observer.Expect('1949 number 7', 'false 2020-02-02 20-02-02');
        Observer.Expect('1949 both ways number 0', 'true 1949-03-05 1949-03-05');
        Observer.Expect('1949 both ways number 1', 'true 1949-03-05 1949-03-05');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 1949-03-05');
        Observer.Expect('1949 both ways number 3', 'true 1949-03-05 1949-03-05');
        Observer.Expect('1949 both ways number 4', 'false 2020-02-02 20-02-02');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 1949-03-05');
        Observer.Expect('1949 both ways number 6', 'true 1949-03-05 1949-03-05');
        Observer.Expect('1949 both ways number 7', 'false 2020-02-02 20-02-02');
        Observer.Expect('2024 number 0', 'true 2024-03-05 24-03-05');
        Observer.Expect('2024 number 1', 'true 2024-03-05 24-03-05');
        Observer.Expect('2024 number 2', 'true 2024-03-05 24-03-05');
        Observer.Expect('2024 number 3', 'true 2024-03-05 24-03-05');
        Observer.Expect('2024 number 4', 'false 2020-02-02 20-02-02');
        Observer.Expect('2024 number 5', 'true 2024-03-05 24-03-05');
        Observer.Expect('2024 number 6', 'true 2024-03-05 24-03-05');
        Observer.Expect('2024 number 7', 'false 2020-02-02 20-02-02');
        Observer.Expect('2050 number 0', 'true 2050-12-31 2050-12-31');
        Observer.Expect('2050 number 1', 'true 2050-12-31 2050-12-31');
        Observer.Expect('2050 number 2', 'true 2050-12-31 2050-12-31');
        Observer.Expect('2050 number 3', 'true 2050-12-31 2050-12-31');
        Observer.Expect('2050 number 4', 'false 2020-02-02 20-02-02');
        Observer.Expect('2050 number 5', 'true 2050-12-31 2050-12-31');
        Observer.Expect('2050 number 6', 'true 2050-12-31 2050-12-31');
        Observer.Expect('2050 number 7', 'false 2020-02-02 20-02-02');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 C24-12-31');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 C24-12-31');
        Observer.Expect('closing 2024 number 2', 'false 2020-02-02 20-02-02');
        Observer.Expect('closing 2024 number 3', 'true 2024-12-31 C24-12-31');
        Observer.Expect('closing 2024 number 4', 'false 2020-02-02 20-02-02');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 C24-12-31');
        Observer.Expect('closing 2024 number 6', 'true 2024-12-31 C24-12-31');
        Observer.Expect('closing 2024 number 7', 'false 2020-02-02 20-02-02');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nbNO_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'nb-NO'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nb-NO', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '05.03.1949 # Date Field: 05.03.1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-05-03 1949-05-03 03.05.1949');
        Observer.Expect('2024-03-05 texts', '05.03.24 # Date Field: 05.03.24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 05.03.24');
        Observer.Expect('2031-03-05 texts', '05.03.31 # Date Field: 05.03.31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 05.03.31');
        Observer.Expect('2035-03-05 texts', '05.03.35 # Date Field: 05.03.35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 05.03.35');
        Observer.Expect('2038-12-13 texts', '13.12.38 # Date Field: 13.12.38 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 13.12.38');
        Observer.Expect('2039-03-05 texts', '05.03.39 # Date Field: 05.03.39 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 05.03.39');
        Observer.Expect('2049-03-05 texts', '05.03.49 # Date Field: 05.03.49 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 05.03.49');
        Observer.Expect('2050-03-05 texts', '05.03.2050 # Date Field: 05.03.2050 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-05-03 2050-05-03 03.05.2050');
        Observer.Expect('closing 2024 texts', 'C31.12.24 # Date Field: C31.12.24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 C31.12.24');
        Observer.Expect('closing 2035 texts', 'C31.12.35 # Date Field: C31.12.35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 C31.12.35');
        Observer.Expect('closing 1949 texts', 'C31.12.1949 # Date Field: C31.12.1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 C31.12.1949');
        Observer.Expect('range texts', '05.03.24..07.04.35 # Date Field: 05.03.24..07.04.35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 05.03.24..07.04.35');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nbNO_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'nb-NO'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nb-NO', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '05.03.35 14:30 # DateTime Field: 05.03.35 14:30');
        Observer.Expect('DateTime minute read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '05.03.35 14:30:15,123 # DateTime Field: 05.03.35 14:30:15,123');
        Observer.Expect('DateTime milliseconds read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime half a second texts', '05.03.24 09:05:07,5 # DateTime Field: 05.03.24 09:05:07,5');
        Observer.Expect('DateTime half a second read back', 'Yes 2024-03-05');
        Observer.Expect('DateTime last second texts', '05.03.24 23:59:59 # DateTime Field: 05.03.24 23:59:59');
        Observer.Expect('DateTime last second read back', 'Yes 2024-03-05');
        Observer.Expect('Time second texts', '09:05:07 # Time Field: 09:05:07 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', '14:30:15,123 # Time Field: 14:30:15,123 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', '09:05:07,5 # Time Field: 09:05:07,5 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nbNO_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, after CurrReport.FormatRegion := 'nb-NO'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nb-NO', 'Milliseconds');
        Observer.Expect('14:30:15.5', '14:30:15 # 14:30:15,5 # 143015.5T # 05.03.24 14:30 # 05.03.24 14:30:15,5 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05.03.24 14:30 # 05.03.24 14:30:15,12 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.05', '14:30:15 # 14:30:15,05 # 143015.05T # 05.03.24 14:30 # 05.03.24 14:30:15,05 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.007', '14:30:15 # 14:30:15,007 # 143015.007T # 05.03.24 14:30 # 05.03.24 14:30:15,007 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05.03.24 14:30 # 05.03.24 14:30:15,12 # 05.03.24 14:30:15');
        Observer.Expect('00:00:00.001', '00:00:00 # 00:00:00,001 # 000000.001T # 05.03.24 00:00 # 05.03.24 00:00:00,001 # 05.03.24 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nbNO_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, after CurrReport.FormatRegion := 'nb-NO'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nb-NO', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 1', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 2', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 3', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 number 4', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 5', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 6', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 number 7', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 both ways number 0', 'true 1949-05-03 03.05.1949');
        Observer.Expect('1949 both ways number 1', 'true 1949-05-03 03.05.1949');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 05.03.1949');
        Observer.Expect('1949 both ways number 3', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 both ways number 4', 'true 1949-03-05 05.03.1949');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 05.03.1949');
        Observer.Expect('1949 both ways number 6', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 both ways number 7', 'true 1949-03-05 05.03.1949');
        Observer.Expect('2024 number 0', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 1', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 2', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 3', 'true 2005-03-24 24.03.05');
        Observer.Expect('2024 number 4', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 5', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 6', 'true 2005-03-24 24.03.05');
        Observer.Expect('2024 number 7', 'true 2024-03-05 05.03.24');
        Observer.Expect('2050 number 0', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 1', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 2', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 3', 'false 2020-02-02 02.02.20');
        Observer.Expect('2050 number 4', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 5', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 6', 'false 2020-02-02 02.02.20');
        Observer.Expect('2050 number 7', 'true 2050-12-31 31.12.2050');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 C31.12.24');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 C31.12.24');
        Observer.Expect('closing 2024 number 2', 'true 2024-12-31 31.12.24');
        Observer.Expect('closing 2024 number 3', 'true 2031-12-24 C24.12.31');
        Observer.Expect('closing 2024 number 4', 'true 2024-12-31 31.12.24');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 C31.12.24');
        Observer.Expect('closing 2024 number 6', 'true 2031-12-24 C24.12.31');
        Observer.Expect('closing 2024 number 7', 'true 2024-12-31 31.12.24');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enUS_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'en-US'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-US', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '03/05/1949 # Date Field: 03/05/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-03-05 1949-03-05 03/05/1949');
        Observer.Expect('2024-03-05 texts', '03/05/24 # Date Field: 03/05/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 03/05/24');
        Observer.Expect('2031-03-05 texts', '03/05/31 # Date Field: 03/05/31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 03/05/31');
        Observer.Expect('2035-03-05 texts', '03/05/35 # Date Field: 03/05/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 03/05/35');
        Observer.Expect('2038-12-13 texts', '12/13/38 # Date Field: 12/13/38 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 12/13/38');
        Observer.Expect('2039-03-05 texts', '03/05/39 # Date Field: 03/05/39 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 03/05/39');
        Observer.Expect('2049-03-05 texts', '03/05/49 # Date Field: 03/05/49 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 03/05/49');
        Observer.Expect('2050-03-05 texts', '03/05/2050 # Date Field: 03/05/2050 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-03-05 2050-03-05 03/05/2050');
        Observer.Expect('closing 2024 texts', 'C12/31/24 # Date Field: C12/31/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 C12/31/24');
        Observer.Expect('closing 2035 texts', 'C12/31/35 # Date Field: C12/31/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 C12/31/35');
        Observer.Expect('closing 1949 texts', 'C12/31/1949 # Date Field: C12/31/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 C12/31/1949');
        Observer.Expect('range texts', '03/05/24..04/07/35 # Date Field: 03/05/24..04/07/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 03/05/24..04/07/35');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enUS_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, after CurrReport.FormatRegion := 'en-US'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-US', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '03/05/35 02:30 PM # DateTime Field: 03/05/35 02:30 PM');
        Observer.Expect('DateTime minute read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '03/05/35 02:30:15.123 PM # DateTime Field: 03/05/35 02:30:15.123 PM');
        Observer.Expect('DateTime milliseconds read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime half a second texts', '03/05/24 09:05:07.5 AM # DateTime Field: 03/05/24 09:05:07.5 AM');
        Observer.Expect('DateTime half a second read back', 'Yes 2024-03-05');
        Observer.Expect('DateTime last second texts', '03/05/24 11:59:59 PM # DateTime Field: 03/05/24 11:59:59 PM');
        Observer.Expect('DateTime last second read back', 'Yes 2024-03-05');
        Observer.Expect('Time second texts', ' 9:05:07 AM # Time Field:  9:05:07 AM # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', ' 2:30:15.123 PM # Time Field:  2:30:15.123 PM # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', ' 9:05:07.5 AM # Time Field:  9:05:07.5 AM # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enUS_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, after CurrReport.FormatRegion := 'en-US'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-US', 'Milliseconds');
        Observer.Expect('14:30:15.5', ' 2:30:15 PM #  2:30:15.5 PM # 143015.5T # 03/05/24 02:30 PM # 03/05/24 02:30:15.5 PM # 03/05/24 02:30:15 PM');
        Observer.Expect('14:30:15.12', ' 2:30:15 PM #  2:30:15.12 PM # 143015.12T # 03/05/24 02:30 PM # 03/05/24 02:30:15.12 PM # 03/05/24 02:30:15 PM');
        Observer.Expect('14:30:15.05', ' 2:30:15 PM #  2:30:15.05 PM # 143015.05T # 03/05/24 02:30 PM # 03/05/24 02:30:15.05 PM # 03/05/24 02:30:15 PM');
        Observer.Expect('14:30:15.007', ' 2:30:15 PM #  2:30:15.007 PM # 143015.007T # 03/05/24 02:30 PM # 03/05/24 02:30:15.007 PM # 03/05/24 02:30:15 PM');
        Observer.Expect('14:30:15.12', ' 2:30:15 PM #  2:30:15.12 PM # 143015.12T # 03/05/24 02:30 PM # 03/05/24 02:30:15.12 PM # 03/05/24 02:30:15 PM');
        Observer.Expect('00:00:00.001', '12:00:00 AM # 12:00:00.001 AM # 000000.001T # 03/05/24 12:00 AM # 03/05/24 12:00:00.001 AM # 03/05/24 12:00:00 AM');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enUS_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, after CurrReport.FormatRegion := 'en-US'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-US', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 12/31/1949');
        Observer.Expect('1949 number 1', 'true 1949-12-31 12/31/1949');
        Observer.Expect('1949 number 2', 'true 1949-12-31 12/31/1949');
        Observer.Expect('1949 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 5', 'true 1949-12-31 12/31/1949');
        Observer.Expect('1949 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 0', 'true 1949-03-05 03/05/1949');
        Observer.Expect('1949 both ways number 1', 'true 1949-03-05 03/05/1949');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 03/05/1949');
        Observer.Expect('1949 both ways number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 03/05/1949');
        Observer.Expect('1949 both ways number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('2024 number 0', 'true 2024-03-05 03/05/24');
        Observer.Expect('2024 number 1', 'true 2024-03-05 03/05/24');
        Observer.Expect('2024 number 2', 'true 2024-03-05 03/05/24');
        Observer.Expect('2024 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('2024 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('2024 number 5', 'true 2024-03-05 03/05/24');
        Observer.Expect('2024 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('2024 number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 0', 'true 2050-12-31 12/31/2050');
        Observer.Expect('2050 number 1', 'true 2050-12-31 12/31/2050');
        Observer.Expect('2050 number 2', 'true 2050-12-31 12/31/2050');
        Observer.Expect('2050 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 5', 'true 2050-12-31 12/31/2050');
        Observer.Expect('2050 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 C12/31/24');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 C12/31/24');
        Observer.Expect('closing 2024 number 2', 'true 2024-12-31 12/31/24');
        Observer.Expect('closing 2024 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('closing 2024 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 C12/31/24');
        Observer.Expect('closing 2024 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('closing 2024 number 7', 'false 2020-02-02 02/02/20');
        Observer.Verify();
    end;

    [Test]
    procedure NoRegion_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, in a report without a region, the control.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, '', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '03/05/1949 # Date Field: 03/05/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-03-05 1949-03-05 03/05/1949');
        Observer.Expect('2024-03-05 texts', '03/05/24 # Date Field: 03/05/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 03/05/24');
        Observer.Expect('2031-03-05 texts', '03/05/31 # Date Field: 03/05/31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 03/05/31');
        Observer.Expect('2035-03-05 texts', '03/05/35 # Date Field: 03/05/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 03/05/35');
        Observer.Expect('2038-12-13 texts', '12/13/38 # Date Field: 12/13/38 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 12/13/38');
        Observer.Expect('2039-03-05 texts', '03/05/39 # Date Field: 03/05/39 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 03/05/39');
        Observer.Expect('2049-03-05 texts', '03/05/49 # Date Field: 03/05/49 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 03/05/49');
        Observer.Expect('2050-03-05 texts', '03/05/2050 # Date Field: 03/05/2050 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-03-05 2050-03-05 03/05/2050');
        Observer.Expect('closing 2024 texts', 'C12/31/24 # Date Field: C12/31/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 C12/31/24');
        Observer.Expect('closing 2035 texts', 'C12/31/35 # Date Field: C12/31/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 C12/31/35');
        Observer.Expect('closing 1949 texts', 'C12/31/1949 # Date Field: C12/31/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 C12/31/1949');
        Observer.Expect('range texts', '03/05/24..04/07/35 # Date Field: 03/05/24..04/07/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 03/05/24..04/07/35');
        Observer.Verify();
    end;

    [Test]
    procedure NoRegion_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, in a report without a region, the control.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, '', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '03/05/35 02:30 PM # DateTime Field: 03/05/35 02:30 PM');
        Observer.Expect('DateTime minute read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '03/05/35 02:30:15.123 PM # DateTime Field: 03/05/35 02:30:15.123 PM');
        Observer.Expect('DateTime milliseconds read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime half a second texts', '03/05/24 09:05:07.5 AM # DateTime Field: 03/05/24 09:05:07.5 AM');
        Observer.Expect('DateTime half a second read back', 'Yes 2024-03-05');
        Observer.Expect('DateTime last second texts', '03/05/24 11:59:59 PM # DateTime Field: 03/05/24 11:59:59 PM');
        Observer.Expect('DateTime last second read back', 'Yes 2024-03-05');
        Observer.Expect('Time second texts', ' 9:05:07 AM # Time Field:  9:05:07 AM # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', ' 2:30:15.123 PM # Time Field:  2:30:15.123 PM # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', ' 9:05:07.5 AM # Time Field:  9:05:07.5 AM # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure NoRegion_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, in a report without a region, the control.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, '', 'Milliseconds');
        Observer.Expect('14:30:15.5', ' 2:30:15 PM #  2:30:15.5 PM # 143015.5T # 03/05/24 02:30 PM # 03/05/24 02:30:15.5 PM # 03/05/24 02:30:15 PM');
        Observer.Expect('14:30:15.12', ' 2:30:15 PM #  2:30:15.12 PM # 143015.12T # 03/05/24 02:30 PM # 03/05/24 02:30:15.12 PM # 03/05/24 02:30:15 PM');
        Observer.Expect('14:30:15.05', ' 2:30:15 PM #  2:30:15.05 PM # 143015.05T # 03/05/24 02:30 PM # 03/05/24 02:30:15.05 PM # 03/05/24 02:30:15 PM');
        Observer.Expect('14:30:15.007', ' 2:30:15 PM #  2:30:15.007 PM # 143015.007T # 03/05/24 02:30 PM # 03/05/24 02:30:15.007 PM # 03/05/24 02:30:15 PM');
        Observer.Expect('14:30:15.12', ' 2:30:15 PM #  2:30:15.12 PM # 143015.12T # 03/05/24 02:30 PM # 03/05/24 02:30:15.12 PM # 03/05/24 02:30:15 PM');
        Observer.Expect('00:00:00.001', '12:00:00 AM # 12:00:00.001 AM # 000000.001T # 03/05/24 12:00 AM # 03/05/24 12:00:00.001 AM # 03/05/24 12:00:00 AM');
        Observer.Verify();
    end;

    [Test]
    procedure NoRegion_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, in a report without a region, the control.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, '', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 12/31/1949');
        Observer.Expect('1949 number 1', 'true 1949-12-31 12/31/1949');
        Observer.Expect('1949 number 2', 'true 1949-12-31 12/31/1949');
        Observer.Expect('1949 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 5', 'true 1949-12-31 12/31/1949');
        Observer.Expect('1949 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 0', 'true 1949-03-05 03/05/1949');
        Observer.Expect('1949 both ways number 1', 'true 1949-03-05 03/05/1949');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 03/05/1949');
        Observer.Expect('1949 both ways number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 03/05/1949');
        Observer.Expect('1949 both ways number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('2024 number 0', 'true 2024-03-05 03/05/24');
        Observer.Expect('2024 number 1', 'true 2024-03-05 03/05/24');
        Observer.Expect('2024 number 2', 'true 2024-03-05 03/05/24');
        Observer.Expect('2024 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('2024 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('2024 number 5', 'true 2024-03-05 03/05/24');
        Observer.Expect('2024 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('2024 number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 0', 'true 2050-12-31 12/31/2050');
        Observer.Expect('2050 number 1', 'true 2050-12-31 12/31/2050');
        Observer.Expect('2050 number 2', 'true 2050-12-31 12/31/2050');
        Observer.Expect('2050 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 5', 'true 2050-12-31 12/31/2050');
        Observer.Expect('2050 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 C12/31/24');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 C12/31/24');
        Observer.Expect('closing 2024 number 2', 'true 2024-12-31 12/31/24');
        Observer.Expect('closing 2024 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('closing 2024 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 C12/31/24');
        Observer.Expect('closing 2024 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('closing 2024 number 7', 'false 2020-02-02 02/02/20');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deDE_OldYears()
    // CLAIM: the format numbers 0 to 9 of a Date in the years 5, 999, 1000 and 9999 and of closing dates in 5 and 999, after CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-DE', 'OldYears');
        Observer.Expect('5 number 0', '[05.03.0005]');
        Observer.Expect('5 number 1', '[05.03.0005]');
        Observer.Expect('5 number 2', '[05030005D]');
        Observer.Expect('5 number 3', '[0005.03.05]');
        Observer.Expect('5 number 4', '[5. March 0005]');
        Observer.Expect('5 number 5', '[05030005]');
        Observer.Expect('5 number 6', '[00050305]');
        Observer.Expect('5 number 7', '[ 5. Mar 0005]');
        Observer.Expect('5 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 number 9', '[0005-03-05]');
        Observer.Expect('999 number 0', '[05.03.0999]');
        Observer.Expect('999 number 1', '[05.03.0999]');
        Observer.Expect('999 number 2', '[05030999D]');
        Observer.Expect('999 number 3', '[0999.03.05]');
        Observer.Expect('999 number 4', '[5. March 0999]');
        Observer.Expect('999 number 5', '[05030999]');
        Observer.Expect('999 number 6', '[09990305]');
        Observer.Expect('999 number 7', '[ 5. Mar 0999]');
        Observer.Expect('999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 number 9', '[0999-03-05]');
        Observer.Expect('1000 number 0', '[05.03.1000]');
        Observer.Expect('1000 number 1', '[05.03.1000]');
        Observer.Expect('1000 number 2', '[05031000D]');
        Observer.Expect('1000 number 3', '[1000.03.05]');
        Observer.Expect('1000 number 4', '[5. March 1000]');
        Observer.Expect('1000 number 5', '[05031000]');
        Observer.Expect('1000 number 6', '[10000305]');
        Observer.Expect('1000 number 7', '[ 5. Mar 1000]');
        Observer.Expect('1000 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1000 number 9', '[1000-03-05]');
        Observer.Expect('9999 number 0', '[05.03.9999]');
        Observer.Expect('9999 number 1', '[05.03.9999]');
        Observer.Expect('9999 number 2', '[05039999D]');
        Observer.Expect('9999 number 3', '[9999.03.05]');
        Observer.Expect('9999 number 4', '[5. March 9999]');
        Observer.Expect('9999 number 5', '[05039999]');
        Observer.Expect('9999 number 6', '[99990305]');
        Observer.Expect('9999 number 7', '[ 5. Mar 9999]');
        Observer.Expect('9999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('9999 number 9', '[9999-03-05]');
        Observer.Expect('5 closing number 0', '[C05.03.0005]');
        Observer.Expect('5 closing number 1', '[C05.03.0005]');
        Observer.Expect('5 closing number 2', '[05030005CD]');
        Observer.Expect('5 closing number 3', '[C0005.03.05]');
        Observer.Expect('5 closing number 4', '[C5. March 0005]');
        Observer.Expect('5 closing number 5', '[C05030005]');
        Observer.Expect('5 closing number 6', '[C00050305]');
        Observer.Expect('5 closing number 7', '[ 5. Mar 0005]');
        Observer.Expect('5 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 closing number 9', '[0005-03-05]');
        Observer.Expect('999 closing number 0', '[C05.03.0999]');
        Observer.Expect('999 closing number 1', '[C05.03.0999]');
        Observer.Expect('999 closing number 2', '[05030999CD]');
        Observer.Expect('999 closing number 3', '[C0999.03.05]');
        Observer.Expect('999 closing number 4', '[C5. March 0999]');
        Observer.Expect('999 closing number 5', '[C05030999]');
        Observer.Expect('999 closing number 6', '[C09990305]');
        Observer.Expect('999 closing number 7', '[ 5. Mar 0999]');
        Observer.Expect('999 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 closing number 9', '[0999-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enGB_OldYears()
    // CLAIM: the format numbers 0 to 9 of a Date in the years 5, 999, 1000 and 9999 and of closing dates in 5 and 999, after CurrReport.FormatRegion := 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-GB', 'OldYears');
        Observer.Expect('5 number 0', '[05/03/0005]');
        Observer.Expect('5 number 1', '[05/03/0005]');
        Observer.Expect('5 number 2', '[05030005D]');
        Observer.Expect('5 number 3', '[0005/03/05]');
        Observer.Expect('5 number 4', '[05 March 0005]');
        Observer.Expect('5 number 5', '[05030005]');
        Observer.Expect('5 number 6', '[00050305]');
        Observer.Expect('5 number 7', '[ 05 Mar 0005]');
        Observer.Expect('5 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 number 9', '[0005-03-05]');
        Observer.Expect('999 number 0', '[05/03/0999]');
        Observer.Expect('999 number 1', '[05/03/0999]');
        Observer.Expect('999 number 2', '[05030999D]');
        Observer.Expect('999 number 3', '[0999/03/05]');
        Observer.Expect('999 number 4', '[05 March 0999]');
        Observer.Expect('999 number 5', '[05030999]');
        Observer.Expect('999 number 6', '[09990305]');
        Observer.Expect('999 number 7', '[ 05 Mar 0999]');
        Observer.Expect('999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 number 9', '[0999-03-05]');
        Observer.Expect('1000 number 0', '[05/03/1000]');
        Observer.Expect('1000 number 1', '[05/03/1000]');
        Observer.Expect('1000 number 2', '[05031000D]');
        Observer.Expect('1000 number 3', '[1000/03/05]');
        Observer.Expect('1000 number 4', '[05 March 1000]');
        Observer.Expect('1000 number 5', '[05031000]');
        Observer.Expect('1000 number 6', '[10000305]');
        Observer.Expect('1000 number 7', '[ 05 Mar 1000]');
        Observer.Expect('1000 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1000 number 9', '[1000-03-05]');
        Observer.Expect('9999 number 0', '[05/03/9999]');
        Observer.Expect('9999 number 1', '[05/03/9999]');
        Observer.Expect('9999 number 2', '[05039999D]');
        Observer.Expect('9999 number 3', '[9999/03/05]');
        Observer.Expect('9999 number 4', '[05 March 9999]');
        Observer.Expect('9999 number 5', '[05039999]');
        Observer.Expect('9999 number 6', '[99990305]');
        Observer.Expect('9999 number 7', '[ 05 Mar 9999]');
        Observer.Expect('9999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('9999 number 9', '[9999-03-05]');
        Observer.Expect('5 closing number 0', '[C05/03/0005]');
        Observer.Expect('5 closing number 1', '[C05/03/0005]');
        Observer.Expect('5 closing number 2', '[05030005CD]');
        Observer.Expect('5 closing number 3', '[C0005/03/05]');
        Observer.Expect('5 closing number 4', '[C05 March 0005]');
        Observer.Expect('5 closing number 5', '[C05030005]');
        Observer.Expect('5 closing number 6', '[C00050305]');
        Observer.Expect('5 closing number 7', '[ 05 Mar 0005]');
        Observer.Expect('5 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 closing number 9', '[0005-03-05]');
        Observer.Expect('999 closing number 0', '[C05/03/0999]');
        Observer.Expect('999 closing number 1', '[C05/03/0999]');
        Observer.Expect('999 closing number 2', '[05030999CD]');
        Observer.Expect('999 closing number 3', '[C0999/03/05]');
        Observer.Expect('999 closing number 4', '[C05 March 0999]');
        Observer.Expect('999 closing number 5', '[C05030999]');
        Observer.Expect('999 closing number 6', '[C09990305]');
        Observer.Expect('999 closing number 7', '[ 05 Mar 0999]');
        Observer.Expect('999 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 closing number 9', '[0999-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_frFR_OldYears()
    // CLAIM: the format numbers 0 to 9 of a Date in the years 5, 999, 1000 and 9999 and of closing dates in 5 and 999, after CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'fr-FR', 'OldYears');
        Observer.Expect('5 number 0', '[05/03/0005]');
        Observer.Expect('5 number 1', '[05/03/0005]');
        Observer.Expect('5 number 2', '[05030005D]');
        Observer.Expect('5 number 3', '[0005/03/05]');
        Observer.Expect('5 number 4', '[5 March 0005]');
        Observer.Expect('5 number 5', '[05030005]');
        Observer.Expect('5 number 6', '[00050305]');
        Observer.Expect('5 number 7', '[ 5 Mar 0005]');
        Observer.Expect('5 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 number 9', '[0005-03-05]');
        Observer.Expect('999 number 0', '[05/03/0999]');
        Observer.Expect('999 number 1', '[05/03/0999]');
        Observer.Expect('999 number 2', '[05030999D]');
        Observer.Expect('999 number 3', '[0999/03/05]');
        Observer.Expect('999 number 4', '[5 March 0999]');
        Observer.Expect('999 number 5', '[05030999]');
        Observer.Expect('999 number 6', '[09990305]');
        Observer.Expect('999 number 7', '[ 5 Mar 0999]');
        Observer.Expect('999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 number 9', '[0999-03-05]');
        Observer.Expect('1000 number 0', '[05/03/1000]');
        Observer.Expect('1000 number 1', '[05/03/1000]');
        Observer.Expect('1000 number 2', '[05031000D]');
        Observer.Expect('1000 number 3', '[1000/03/05]');
        Observer.Expect('1000 number 4', '[5 March 1000]');
        Observer.Expect('1000 number 5', '[05031000]');
        Observer.Expect('1000 number 6', '[10000305]');
        Observer.Expect('1000 number 7', '[ 5 Mar 1000]');
        Observer.Expect('1000 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1000 number 9', '[1000-03-05]');
        Observer.Expect('9999 number 0', '[05/03/9999]');
        Observer.Expect('9999 number 1', '[05/03/9999]');
        Observer.Expect('9999 number 2', '[05039999D]');
        Observer.Expect('9999 number 3', '[9999/03/05]');
        Observer.Expect('9999 number 4', '[5 March 9999]');
        Observer.Expect('9999 number 5', '[05039999]');
        Observer.Expect('9999 number 6', '[99990305]');
        Observer.Expect('9999 number 7', '[ 5 Mar 9999]');
        Observer.Expect('9999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('9999 number 9', '[9999-03-05]');
        Observer.Expect('5 closing number 0', '[C05/03/0005]');
        Observer.Expect('5 closing number 1', '[C05/03/0005]');
        Observer.Expect('5 closing number 2', '[05030005CD]');
        Observer.Expect('5 closing number 3', '[C0005/03/05]');
        Observer.Expect('5 closing number 4', '[C5 March 0005]');
        Observer.Expect('5 closing number 5', '[C05030005]');
        Observer.Expect('5 closing number 6', '[C00050305]');
        Observer.Expect('5 closing number 7', '[ 5 Mar 0005]');
        Observer.Expect('5 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 closing number 9', '[0005-03-05]');
        Observer.Expect('999 closing number 0', '[C05/03/0999]');
        Observer.Expect('999 closing number 1', '[C05/03/0999]');
        Observer.Expect('999 closing number 2', '[05030999CD]');
        Observer.Expect('999 closing number 3', '[C0999/03/05]');
        Observer.Expect('999 closing number 4', '[C5 March 0999]');
        Observer.Expect('999 closing number 5', '[C05030999]');
        Observer.Expect('999 closing number 6', '[C09990305]');
        Observer.Expect('999 closing number 7', '[ 5 Mar 0999]');
        Observer.Expect('999 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 closing number 9', '[0999-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_jaJP_OldYears()
    // CLAIM: the format numbers 0 to 9 of a Date in the years 5, 999, 1000 and 9999 and of closing dates in 5 and 999, after CurrReport.FormatRegion := 'ja-JP'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'ja-JP', 'OldYears');
        Observer.Expect('5 number 0', '[0005/03/05]');
        Observer.Expect('5 number 1', '[0005/03/05]');
        Observer.Expect('5 number 2', '[00050305D]');
        Observer.Expect('5 number 3', '[0005/03/05]');
        Observer.Expect('5 number 4', '[0005年3月5日]');
        Observer.Expect('5 number 5', '[00050305]');
        Observer.Expect('5 number 6', '[00050305]');
        Observer.Expect('5 number 7', '[0005年3月5日]');
        Observer.Expect('5 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 number 9', '[0005-03-05]');
        Observer.Expect('999 number 0', '[0999/03/05]');
        Observer.Expect('999 number 1', '[0999/03/05]');
        Observer.Expect('999 number 2', '[09990305D]');
        Observer.Expect('999 number 3', '[0999/03/05]');
        Observer.Expect('999 number 4', '[0999年3月5日]');
        Observer.Expect('999 number 5', '[09990305]');
        Observer.Expect('999 number 6', '[09990305]');
        Observer.Expect('999 number 7', '[0999年3月5日]');
        Observer.Expect('999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 number 9', '[0999-03-05]');
        Observer.Expect('1000 number 0', '[1000/03/05]');
        Observer.Expect('1000 number 1', '[1000/03/05]');
        Observer.Expect('1000 number 2', '[10000305D]');
        Observer.Expect('1000 number 3', '[1000/03/05]');
        Observer.Expect('1000 number 4', '[1000年3月5日]');
        Observer.Expect('1000 number 5', '[10000305]');
        Observer.Expect('1000 number 6', '[10000305]');
        Observer.Expect('1000 number 7', '[1000年3月5日]');
        Observer.Expect('1000 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1000 number 9', '[1000-03-05]');
        Observer.Expect('9999 number 0', '[9999/03/05]');
        Observer.Expect('9999 number 1', '[9999/03/05]');
        Observer.Expect('9999 number 2', '[99990305D]');
        Observer.Expect('9999 number 3', '[9999/03/05]');
        Observer.Expect('9999 number 4', '[9999年3月5日]');
        Observer.Expect('9999 number 5', '[99990305]');
        Observer.Expect('9999 number 6', '[99990305]');
        Observer.Expect('9999 number 7', '[9999年3月5日]');
        Observer.Expect('9999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('9999 number 9', '[9999-03-05]');
        Observer.Expect('5 closing number 0', '[C0005/03/05]');
        Observer.Expect('5 closing number 1', '[C0005/03/05]');
        Observer.Expect('5 closing number 2', '[00050305CD]');
        Observer.Expect('5 closing number 3', '[C0005/03/05]');
        Observer.Expect('5 closing number 4', '[0005年3月C5日]');
        Observer.Expect('5 closing number 5', '[C00050305]');
        Observer.Expect('5 closing number 6', '[C00050305]');
        Observer.Expect('5 closing number 7', '[0005年3月5日]');
        Observer.Expect('5 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 closing number 9', '[0005-03-05]');
        Observer.Expect('999 closing number 0', '[C0999/03/05]');
        Observer.Expect('999 closing number 1', '[C0999/03/05]');
        Observer.Expect('999 closing number 2', '[09990305CD]');
        Observer.Expect('999 closing number 3', '[C0999/03/05]');
        Observer.Expect('999 closing number 4', '[0999年3月C5日]');
        Observer.Expect('999 closing number 5', '[C09990305]');
        Observer.Expect('999 closing number 6', '[C09990305]');
        Observer.Expect('999 closing number 7', '[0999年3月5日]');
        Observer.Expect('999 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 closing number 9', '[0999-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_daDK_OldYears()
    // CLAIM: the format numbers 0 to 9 of a Date in the years 5, 999, 1000 and 9999 and of closing dates in 5 and 999, after CurrReport.FormatRegion := 'da-DK'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'da-DK', 'OldYears');
        Observer.Expect('5 number 0', '[05-03-0005]');
        Observer.Expect('5 number 1', '[05-03-0005]');
        Observer.Expect('5 number 2', '[05030005D]');
        Observer.Expect('5 number 3', '[0005-03-05]');
        Observer.Expect('5 number 4', '[5. March 0005]');
        Observer.Expect('5 number 5', '[05030005]');
        Observer.Expect('5 number 6', '[00050305]');
        Observer.Expect('5 number 7', '[ 5. Mar 0005]');
        Observer.Expect('5 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 number 9', '[0005-03-05]');
        Observer.Expect('999 number 0', '[05-03-0999]');
        Observer.Expect('999 number 1', '[05-03-0999]');
        Observer.Expect('999 number 2', '[05030999D]');
        Observer.Expect('999 number 3', '[0999-03-05]');
        Observer.Expect('999 number 4', '[5. March 0999]');
        Observer.Expect('999 number 5', '[05030999]');
        Observer.Expect('999 number 6', '[09990305]');
        Observer.Expect('999 number 7', '[ 5. Mar 0999]');
        Observer.Expect('999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 number 9', '[0999-03-05]');
        Observer.Expect('1000 number 0', '[05-03-1000]');
        Observer.Expect('1000 number 1', '[05-03-1000]');
        Observer.Expect('1000 number 2', '[05031000D]');
        Observer.Expect('1000 number 3', '[1000-03-05]');
        Observer.Expect('1000 number 4', '[5. March 1000]');
        Observer.Expect('1000 number 5', '[05031000]');
        Observer.Expect('1000 number 6', '[10000305]');
        Observer.Expect('1000 number 7', '[ 5. Mar 1000]');
        Observer.Expect('1000 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1000 number 9', '[1000-03-05]');
        Observer.Expect('9999 number 0', '[05-03-9999]');
        Observer.Expect('9999 number 1', '[05-03-9999]');
        Observer.Expect('9999 number 2', '[05039999D]');
        Observer.Expect('9999 number 3', '[9999-03-05]');
        Observer.Expect('9999 number 4', '[5. March 9999]');
        Observer.Expect('9999 number 5', '[05039999]');
        Observer.Expect('9999 number 6', '[99990305]');
        Observer.Expect('9999 number 7', '[ 5. Mar 9999]');
        Observer.Expect('9999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('9999 number 9', '[9999-03-05]');
        Observer.Expect('5 closing number 0', '[C05-03-0005]');
        Observer.Expect('5 closing number 1', '[C05-03-0005]');
        Observer.Expect('5 closing number 2', '[05030005CD]');
        Observer.Expect('5 closing number 3', '[C0005-03-05]');
        Observer.Expect('5 closing number 4', '[C5. March 0005]');
        Observer.Expect('5 closing number 5', '[C05030005]');
        Observer.Expect('5 closing number 6', '[C00050305]');
        Observer.Expect('5 closing number 7', '[ 5. Mar 0005]');
        Observer.Expect('5 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 closing number 9', '[0005-03-05]');
        Observer.Expect('999 closing number 0', '[C05-03-0999]');
        Observer.Expect('999 closing number 1', '[C05-03-0999]');
        Observer.Expect('999 closing number 2', '[05030999CD]');
        Observer.Expect('999 closing number 3', '[C0999-03-05]');
        Observer.Expect('999 closing number 4', '[C5. March 0999]');
        Observer.Expect('999 closing number 5', '[C05030999]');
        Observer.Expect('999 closing number 6', '[C09990305]');
        Observer.Expect('999 closing number 7', '[ 5. Mar 0999]');
        Observer.Expect('999 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 closing number 9', '[0999-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nlNL_OldYears()
    // CLAIM: the format numbers 0 to 9 of a Date in the years 5, 999, 1000 and 9999 and of closing dates in 5 and 999, after CurrReport.FormatRegion := 'nl-NL'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nl-NL', 'OldYears');
        Observer.Expect('5 number 0', '[05-03-0005]');
        Observer.Expect('5 number 1', '[05-03-0005]');
        Observer.Expect('5 number 2', '[05030005D]');
        Observer.Expect('5 number 3', '[0005-03-05]');
        Observer.Expect('5 number 4', '[5 March 0005]');
        Observer.Expect('5 number 5', '[05030005]');
        Observer.Expect('5 number 6', '[00050305]');
        Observer.Expect('5 number 7', '[ 5 Mar 0005]');
        Observer.Expect('5 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 number 9', '[0005-03-05]');
        Observer.Expect('999 number 0', '[05-03-0999]');
        Observer.Expect('999 number 1', '[05-03-0999]');
        Observer.Expect('999 number 2', '[05030999D]');
        Observer.Expect('999 number 3', '[0999-03-05]');
        Observer.Expect('999 number 4', '[5 March 0999]');
        Observer.Expect('999 number 5', '[05030999]');
        Observer.Expect('999 number 6', '[09990305]');
        Observer.Expect('999 number 7', '[ 5 Mar 0999]');
        Observer.Expect('999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 number 9', '[0999-03-05]');
        Observer.Expect('1000 number 0', '[05-03-1000]');
        Observer.Expect('1000 number 1', '[05-03-1000]');
        Observer.Expect('1000 number 2', '[05031000D]');
        Observer.Expect('1000 number 3', '[1000-03-05]');
        Observer.Expect('1000 number 4', '[5 March 1000]');
        Observer.Expect('1000 number 5', '[05031000]');
        Observer.Expect('1000 number 6', '[10000305]');
        Observer.Expect('1000 number 7', '[ 5 Mar 1000]');
        Observer.Expect('1000 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1000 number 9', '[1000-03-05]');
        Observer.Expect('9999 number 0', '[05-03-9999]');
        Observer.Expect('9999 number 1', '[05-03-9999]');
        Observer.Expect('9999 number 2', '[05039999D]');
        Observer.Expect('9999 number 3', '[9999-03-05]');
        Observer.Expect('9999 number 4', '[5 March 9999]');
        Observer.Expect('9999 number 5', '[05039999]');
        Observer.Expect('9999 number 6', '[99990305]');
        Observer.Expect('9999 number 7', '[ 5 Mar 9999]');
        Observer.Expect('9999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('9999 number 9', '[9999-03-05]');
        Observer.Expect('5 closing number 0', '[C05-03-0005]');
        Observer.Expect('5 closing number 1', '[C05-03-0005]');
        Observer.Expect('5 closing number 2', '[05030005CD]');
        Observer.Expect('5 closing number 3', '[C0005-03-05]');
        Observer.Expect('5 closing number 4', '[C5 March 0005]');
        Observer.Expect('5 closing number 5', '[C05030005]');
        Observer.Expect('5 closing number 6', '[C00050305]');
        Observer.Expect('5 closing number 7', '[ 5 Mar 0005]');
        Observer.Expect('5 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 closing number 9', '[0005-03-05]');
        Observer.Expect('999 closing number 0', '[C05-03-0999]');
        Observer.Expect('999 closing number 1', '[C05-03-0999]');
        Observer.Expect('999 closing number 2', '[05030999CD]');
        Observer.Expect('999 closing number 3', '[C0999-03-05]');
        Observer.Expect('999 closing number 4', '[C5 March 0999]');
        Observer.Expect('999 closing number 5', '[C05030999]');
        Observer.Expect('999 closing number 6', '[C09990305]');
        Observer.Expect('999 closing number 7', '[ 5 Mar 0999]');
        Observer.Expect('999 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 closing number 9', '[0999-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deCH_OldYears()
    // CLAIM: the format numbers 0 to 9 of a Date in the years 5, 999, 1000 and 9999 and of closing dates in 5 and 999, after CurrReport.FormatRegion := 'de-CH'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-CH', 'OldYears');
        Observer.Expect('5 number 0', '[05.03.0005]');
        Observer.Expect('5 number 1', '[05.03.0005]');
        Observer.Expect('5 number 2', '[05030005D]');
        Observer.Expect('5 number 3', '[0005.03.05]');
        Observer.Expect('5 number 4', '[5. March 0005]');
        Observer.Expect('5 number 5', '[05030005]');
        Observer.Expect('5 number 6', '[00050305]');
        Observer.Expect('5 number 7', '[ 5. Mar 0005]');
        Observer.Expect('5 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 number 9', '[0005-03-05]');
        Observer.Expect('999 number 0', '[05.03.0999]');
        Observer.Expect('999 number 1', '[05.03.0999]');
        Observer.Expect('999 number 2', '[05030999D]');
        Observer.Expect('999 number 3', '[0999.03.05]');
        Observer.Expect('999 number 4', '[5. March 0999]');
        Observer.Expect('999 number 5', '[05030999]');
        Observer.Expect('999 number 6', '[09990305]');
        Observer.Expect('999 number 7', '[ 5. Mar 0999]');
        Observer.Expect('999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 number 9', '[0999-03-05]');
        Observer.Expect('1000 number 0', '[05.03.1000]');
        Observer.Expect('1000 number 1', '[05.03.1000]');
        Observer.Expect('1000 number 2', '[05031000D]');
        Observer.Expect('1000 number 3', '[1000.03.05]');
        Observer.Expect('1000 number 4', '[5. March 1000]');
        Observer.Expect('1000 number 5', '[05031000]');
        Observer.Expect('1000 number 6', '[10000305]');
        Observer.Expect('1000 number 7', '[ 5. Mar 1000]');
        Observer.Expect('1000 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1000 number 9', '[1000-03-05]');
        Observer.Expect('9999 number 0', '[05.03.9999]');
        Observer.Expect('9999 number 1', '[05.03.9999]');
        Observer.Expect('9999 number 2', '[05039999D]');
        Observer.Expect('9999 number 3', '[9999.03.05]');
        Observer.Expect('9999 number 4', '[5. March 9999]');
        Observer.Expect('9999 number 5', '[05039999]');
        Observer.Expect('9999 number 6', '[99990305]');
        Observer.Expect('9999 number 7', '[ 5. Mar 9999]');
        Observer.Expect('9999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('9999 number 9', '[9999-03-05]');
        Observer.Expect('5 closing number 0', '[C05.03.0005]');
        Observer.Expect('5 closing number 1', '[C05.03.0005]');
        Observer.Expect('5 closing number 2', '[05030005CD]');
        Observer.Expect('5 closing number 3', '[C0005.03.05]');
        Observer.Expect('5 closing number 4', '[C5. March 0005]');
        Observer.Expect('5 closing number 5', '[C05030005]');
        Observer.Expect('5 closing number 6', '[C00050305]');
        Observer.Expect('5 closing number 7', '[ 5. Mar 0005]');
        Observer.Expect('5 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 closing number 9', '[0005-03-05]');
        Observer.Expect('999 closing number 0', '[C05.03.0999]');
        Observer.Expect('999 closing number 1', '[C05.03.0999]');
        Observer.Expect('999 closing number 2', '[05030999CD]');
        Observer.Expect('999 closing number 3', '[C0999.03.05]');
        Observer.Expect('999 closing number 4', '[C5. March 0999]');
        Observer.Expect('999 closing number 5', '[C05030999]');
        Observer.Expect('999 closing number 6', '[C09990305]');
        Observer.Expect('999 closing number 7', '[ 5. Mar 0999]');
        Observer.Expect('999 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 closing number 9', '[0999-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_itIT_OldYears()
    // CLAIM: the format numbers 0 to 9 of a Date in the years 5, 999, 1000 and 9999 and of closing dates in 5 and 999, after CurrReport.FormatRegion := 'it-IT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'it-IT', 'OldYears');
        Observer.Expect('5 number 0', '[05/03/0005]');
        Observer.Expect('5 number 1', '[05/03/0005]');
        Observer.Expect('5 number 2', '[05030005D]');
        Observer.Expect('5 number 3', '[0005/03/05]');
        Observer.Expect('5 number 4', '[5 March 0005]');
        Observer.Expect('5 number 5', '[05030005]');
        Observer.Expect('5 number 6', '[00050305]');
        Observer.Expect('5 number 7', '[ 5 Mar 0005]');
        Observer.Expect('5 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 number 9', '[0005-03-05]');
        Observer.Expect('999 number 0', '[05/03/0999]');
        Observer.Expect('999 number 1', '[05/03/0999]');
        Observer.Expect('999 number 2', '[05030999D]');
        Observer.Expect('999 number 3', '[0999/03/05]');
        Observer.Expect('999 number 4', '[5 March 0999]');
        Observer.Expect('999 number 5', '[05030999]');
        Observer.Expect('999 number 6', '[09990305]');
        Observer.Expect('999 number 7', '[ 5 Mar 0999]');
        Observer.Expect('999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 number 9', '[0999-03-05]');
        Observer.Expect('1000 number 0', '[05/03/1000]');
        Observer.Expect('1000 number 1', '[05/03/1000]');
        Observer.Expect('1000 number 2', '[05031000D]');
        Observer.Expect('1000 number 3', '[1000/03/05]');
        Observer.Expect('1000 number 4', '[5 March 1000]');
        Observer.Expect('1000 number 5', '[05031000]');
        Observer.Expect('1000 number 6', '[10000305]');
        Observer.Expect('1000 number 7', '[ 5 Mar 1000]');
        Observer.Expect('1000 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1000 number 9', '[1000-03-05]');
        Observer.Expect('9999 number 0', '[05/03/9999]');
        Observer.Expect('9999 number 1', '[05/03/9999]');
        Observer.Expect('9999 number 2', '[05039999D]');
        Observer.Expect('9999 number 3', '[9999/03/05]');
        Observer.Expect('9999 number 4', '[5 March 9999]');
        Observer.Expect('9999 number 5', '[05039999]');
        Observer.Expect('9999 number 6', '[99990305]');
        Observer.Expect('9999 number 7', '[ 5 Mar 9999]');
        Observer.Expect('9999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('9999 number 9', '[9999-03-05]');
        Observer.Expect('5 closing number 0', '[C05/03/0005]');
        Observer.Expect('5 closing number 1', '[C05/03/0005]');
        Observer.Expect('5 closing number 2', '[05030005CD]');
        Observer.Expect('5 closing number 3', '[C0005/03/05]');
        Observer.Expect('5 closing number 4', '[C5 March 0005]');
        Observer.Expect('5 closing number 5', '[C05030005]');
        Observer.Expect('5 closing number 6', '[C00050305]');
        Observer.Expect('5 closing number 7', '[ 5 Mar 0005]');
        Observer.Expect('5 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 closing number 9', '[0005-03-05]');
        Observer.Expect('999 closing number 0', '[C05/03/0999]');
        Observer.Expect('999 closing number 1', '[C05/03/0999]');
        Observer.Expect('999 closing number 2', '[05030999CD]');
        Observer.Expect('999 closing number 3', '[C0999/03/05]');
        Observer.Expect('999 closing number 4', '[C5 March 0999]');
        Observer.Expect('999 closing number 5', '[C05030999]');
        Observer.Expect('999 closing number 6', '[C09990305]');
        Observer.Expect('999 closing number 7', '[ 5 Mar 0999]');
        Observer.Expect('999 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 closing number 9', '[0999-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_esES_OldYears()
    // CLAIM: the format numbers 0 to 9 of a Date in the years 5, 999, 1000 and 9999 and of closing dates in 5 and 999, after CurrReport.FormatRegion := 'es-ES'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'es-ES', 'OldYears');
        Observer.Expect('5 number 0', '[05/03/0005]');
        Observer.Expect('5 number 1', '[05/03/0005]');
        Observer.Expect('5 number 2', '[05030005D]');
        Observer.Expect('5 number 3', '[0005/03/05]');
        Observer.Expect('5 number 4', '[5 de March de 0005]');
        Observer.Expect('5 number 5', '[05030005]');
        Observer.Expect('5 number 6', '[00050305]');
        Observer.Expect('5 number 7', '[ 5 de Mar de 0005]');
        Observer.Expect('5 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 number 9', '[0005-03-05]');
        Observer.Expect('999 number 0', '[05/03/0999]');
        Observer.Expect('999 number 1', '[05/03/0999]');
        Observer.Expect('999 number 2', '[05030999D]');
        Observer.Expect('999 number 3', '[0999/03/05]');
        Observer.Expect('999 number 4', '[5 de March de 0999]');
        Observer.Expect('999 number 5', '[05030999]');
        Observer.Expect('999 number 6', '[09990305]');
        Observer.Expect('999 number 7', '[ 5 de Mar de 0999]');
        Observer.Expect('999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 number 9', '[0999-03-05]');
        Observer.Expect('1000 number 0', '[05/03/1000]');
        Observer.Expect('1000 number 1', '[05/03/1000]');
        Observer.Expect('1000 number 2', '[05031000D]');
        Observer.Expect('1000 number 3', '[1000/03/05]');
        Observer.Expect('1000 number 4', '[5 de March de 1000]');
        Observer.Expect('1000 number 5', '[05031000]');
        Observer.Expect('1000 number 6', '[10000305]');
        Observer.Expect('1000 number 7', '[ 5 de Mar de 1000]');
        Observer.Expect('1000 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1000 number 9', '[1000-03-05]');
        Observer.Expect('9999 number 0', '[05/03/9999]');
        Observer.Expect('9999 number 1', '[05/03/9999]');
        Observer.Expect('9999 number 2', '[05039999D]');
        Observer.Expect('9999 number 3', '[9999/03/05]');
        Observer.Expect('9999 number 4', '[5 de March de 9999]');
        Observer.Expect('9999 number 5', '[05039999]');
        Observer.Expect('9999 number 6', '[99990305]');
        Observer.Expect('9999 number 7', '[ 5 de Mar de 9999]');
        Observer.Expect('9999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('9999 number 9', '[9999-03-05]');
        Observer.Expect('5 closing number 0', '[C05/03/0005]');
        Observer.Expect('5 closing number 1', '[C05/03/0005]');
        Observer.Expect('5 closing number 2', '[05030005CD]');
        Observer.Expect('5 closing number 3', '[C0005/03/05]');
        Observer.Expect('5 closing number 4', '[C5 de March de 0005]');
        Observer.Expect('5 closing number 5', '[C05030005]');
        Observer.Expect('5 closing number 6', '[C00050305]');
        Observer.Expect('5 closing number 7', '[ 5 de Mar de 0005]');
        Observer.Expect('5 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 closing number 9', '[0005-03-05]');
        Observer.Expect('999 closing number 0', '[C05/03/0999]');
        Observer.Expect('999 closing number 1', '[C05/03/0999]');
        Observer.Expect('999 closing number 2', '[05030999CD]');
        Observer.Expect('999 closing number 3', '[C0999/03/05]');
        Observer.Expect('999 closing number 4', '[C5 de March de 0999]');
        Observer.Expect('999 closing number 5', '[C05030999]');
        Observer.Expect('999 closing number 6', '[C09990305]');
        Observer.Expect('999 closing number 7', '[ 5 de Mar de 0999]');
        Observer.Expect('999 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 closing number 9', '[0999-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_svSE_OldYears()
    // CLAIM: the format numbers 0 to 9 of a Date in the years 5, 999, 1000 and 9999 and of closing dates in 5 and 999, after CurrReport.FormatRegion := 'sv-SE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'sv-SE', 'OldYears');
        Observer.Expect('5 number 0', '[0005-03-05]');
        Observer.Expect('5 number 1', '[0005-03-05]');
        Observer.Expect('5 number 2', '[00050305D]');
        Observer.Expect('5 number 3', '[0005-03-05]');
        Observer.Expect('5 number 4', '[den 5 March 0005]');
        Observer.Expect('5 number 5', '[00050305]');
        Observer.Expect('5 number 6', '[00050305]');
        Observer.Expect('5 number 7', '[den 5 Mar 0005]');
        Observer.Expect('5 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 number 9', '[0005-03-05]');
        Observer.Expect('999 number 0', '[0999-03-05]');
        Observer.Expect('999 number 1', '[0999-03-05]');
        Observer.Expect('999 number 2', '[09990305D]');
        Observer.Expect('999 number 3', '[0999-03-05]');
        Observer.Expect('999 number 4', '[den 5 March 0999]');
        Observer.Expect('999 number 5', '[09990305]');
        Observer.Expect('999 number 6', '[09990305]');
        Observer.Expect('999 number 7', '[den 5 Mar 0999]');
        Observer.Expect('999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 number 9', '[0999-03-05]');
        Observer.Expect('1000 number 0', '[1000-03-05]');
        Observer.Expect('1000 number 1', '[1000-03-05]');
        Observer.Expect('1000 number 2', '[10000305D]');
        Observer.Expect('1000 number 3', '[1000-03-05]');
        Observer.Expect('1000 number 4', '[den 5 March 1000]');
        Observer.Expect('1000 number 5', '[10000305]');
        Observer.Expect('1000 number 6', '[10000305]');
        Observer.Expect('1000 number 7', '[den 5 Mar 1000]');
        Observer.Expect('1000 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1000 number 9', '[1000-03-05]');
        Observer.Expect('9999 number 0', '[9999-03-05]');
        Observer.Expect('9999 number 1', '[9999-03-05]');
        Observer.Expect('9999 number 2', '[99990305D]');
        Observer.Expect('9999 number 3', '[9999-03-05]');
        Observer.Expect('9999 number 4', '[den 5 March 9999]');
        Observer.Expect('9999 number 5', '[99990305]');
        Observer.Expect('9999 number 6', '[99990305]');
        Observer.Expect('9999 number 7', '[den 5 Mar 9999]');
        Observer.Expect('9999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('9999 number 9', '[9999-03-05]');
        Observer.Expect('5 closing number 0', '[C0005-03-05]');
        Observer.Expect('5 closing number 1', '[C0005-03-05]');
        Observer.Expect('5 closing number 2', '[00050305CD]');
        Observer.Expect('5 closing number 3', '[C0005-03-05]');
        Observer.Expect('5 closing number 4', '[Cden 5 March 0005]');
        Observer.Expect('5 closing number 5', '[C00050305]');
        Observer.Expect('5 closing number 6', '[C00050305]');
        Observer.Expect('5 closing number 7', '[den 5 Mar 0005]');
        Observer.Expect('5 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 closing number 9', '[0005-03-05]');
        Observer.Expect('999 closing number 0', '[C0999-03-05]');
        Observer.Expect('999 closing number 1', '[C0999-03-05]');
        Observer.Expect('999 closing number 2', '[09990305CD]');
        Observer.Expect('999 closing number 3', '[C0999-03-05]');
        Observer.Expect('999 closing number 4', '[Cden 5 March 0999]');
        Observer.Expect('999 closing number 5', '[C09990305]');
        Observer.Expect('999 closing number 6', '[C09990305]');
        Observer.Expect('999 closing number 7', '[den 5 Mar 0999]');
        Observer.Expect('999 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 closing number 9', '[0999-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_nbNO_OldYears()
    // CLAIM: the format numbers 0 to 9 of a Date in the years 5, 999, 1000 and 9999 and of closing dates in 5 and 999, after CurrReport.FormatRegion := 'nb-NO'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'nb-NO', 'OldYears');
        Observer.Expect('5 number 0', '[05.03.0005]');
        Observer.Expect('5 number 1', '[05.03.0005]');
        Observer.Expect('5 number 2', '[05030005D]');
        Observer.Expect('5 number 3', '[0005.03.05]');
        Observer.Expect('5 number 4', '[5. March 0005]');
        Observer.Expect('5 number 5', '[05030005]');
        Observer.Expect('5 number 6', '[00050305]');
        Observer.Expect('5 number 7', '[ 5. Mar 0005]');
        Observer.Expect('5 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 number 9', '[0005-03-05]');
        Observer.Expect('999 number 0', '[05.03.0999]');
        Observer.Expect('999 number 1', '[05.03.0999]');
        Observer.Expect('999 number 2', '[05030999D]');
        Observer.Expect('999 number 3', '[0999.03.05]');
        Observer.Expect('999 number 4', '[5. March 0999]');
        Observer.Expect('999 number 5', '[05030999]');
        Observer.Expect('999 number 6', '[09990305]');
        Observer.Expect('999 number 7', '[ 5. Mar 0999]');
        Observer.Expect('999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 number 9', '[0999-03-05]');
        Observer.Expect('1000 number 0', '[05.03.1000]');
        Observer.Expect('1000 number 1', '[05.03.1000]');
        Observer.Expect('1000 number 2', '[05031000D]');
        Observer.Expect('1000 number 3', '[1000.03.05]');
        Observer.Expect('1000 number 4', '[5. March 1000]');
        Observer.Expect('1000 number 5', '[05031000]');
        Observer.Expect('1000 number 6', '[10000305]');
        Observer.Expect('1000 number 7', '[ 5. Mar 1000]');
        Observer.Expect('1000 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1000 number 9', '[1000-03-05]');
        Observer.Expect('9999 number 0', '[05.03.9999]');
        Observer.Expect('9999 number 1', '[05.03.9999]');
        Observer.Expect('9999 number 2', '[05039999D]');
        Observer.Expect('9999 number 3', '[9999.03.05]');
        Observer.Expect('9999 number 4', '[5. March 9999]');
        Observer.Expect('9999 number 5', '[05039999]');
        Observer.Expect('9999 number 6', '[99990305]');
        Observer.Expect('9999 number 7', '[ 5. Mar 9999]');
        Observer.Expect('9999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('9999 number 9', '[9999-03-05]');
        Observer.Expect('5 closing number 0', '[C05.03.0005]');
        Observer.Expect('5 closing number 1', '[C05.03.0005]');
        Observer.Expect('5 closing number 2', '[05030005CD]');
        Observer.Expect('5 closing number 3', '[C0005.03.05]');
        Observer.Expect('5 closing number 4', '[C5. March 0005]');
        Observer.Expect('5 closing number 5', '[C05030005]');
        Observer.Expect('5 closing number 6', '[C00050305]');
        Observer.Expect('5 closing number 7', '[ 5. Mar 0005]');
        Observer.Expect('5 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 closing number 9', '[0005-03-05]');
        Observer.Expect('999 closing number 0', '[C05.03.0999]');
        Observer.Expect('999 closing number 1', '[C05.03.0999]');
        Observer.Expect('999 closing number 2', '[05030999CD]');
        Observer.Expect('999 closing number 3', '[C0999.03.05]');
        Observer.Expect('999 closing number 4', '[C5. March 0999]');
        Observer.Expect('999 closing number 5', '[C05030999]');
        Observer.Expect('999 closing number 6', '[C09990305]');
        Observer.Expect('999 closing number 7', '[ 5. Mar 0999]');
        Observer.Expect('999 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 closing number 9', '[0999-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure NoRegion_OldYears()
    // CLAIM: the format numbers 0 to 9 of a Date in the years 5, 999, 1000 and 9999 and of closing dates in 5 and 999, in a report without a region, the control.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, '', 'OldYears');
        Observer.Expect('5 number 0', '[03/05/0005]');
        Observer.Expect('5 number 1', '[03/05/0005]');
        Observer.Expect('5 number 2', '[03050005D]');
        Observer.Expect('5 number 3', '[0005/03/05]');
        Observer.Expect('5 number 4', '[March 5, 0005]');
        Observer.Expect('5 number 5', '[03050005]');
        Observer.Expect('5 number 6', '[00050305]');
        Observer.Expect('5 number 7', '[Mar 5, 0005]');
        Observer.Expect('5 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 number 9', '[0005-03-05]');
        Observer.Expect('999 number 0', '[03/05/0999]');
        Observer.Expect('999 number 1', '[03/05/0999]');
        Observer.Expect('999 number 2', '[03050999D]');
        Observer.Expect('999 number 3', '[0999/03/05]');
        Observer.Expect('999 number 4', '[March 5, 0999]');
        Observer.Expect('999 number 5', '[03050999]');
        Observer.Expect('999 number 6', '[09990305]');
        Observer.Expect('999 number 7', '[Mar 5, 0999]');
        Observer.Expect('999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 number 9', '[0999-03-05]');
        Observer.Expect('1000 number 0', '[03/05/1000]');
        Observer.Expect('1000 number 1', '[03/05/1000]');
        Observer.Expect('1000 number 2', '[03051000D]');
        Observer.Expect('1000 number 3', '[1000/03/05]');
        Observer.Expect('1000 number 4', '[March 5, 1000]');
        Observer.Expect('1000 number 5', '[03051000]');
        Observer.Expect('1000 number 6', '[10000305]');
        Observer.Expect('1000 number 7', '[Mar 5, 1000]');
        Observer.Expect('1000 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1000 number 9', '[1000-03-05]');
        Observer.Expect('9999 number 0', '[03/05/9999]');
        Observer.Expect('9999 number 1', '[03/05/9999]');
        Observer.Expect('9999 number 2', '[03059999D]');
        Observer.Expect('9999 number 3', '[9999/03/05]');
        Observer.Expect('9999 number 4', '[March 5, 9999]');
        Observer.Expect('9999 number 5', '[03059999]');
        Observer.Expect('9999 number 6', '[99990305]');
        Observer.Expect('9999 number 7', '[Mar 5, 9999]');
        Observer.Expect('9999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('9999 number 9', '[9999-03-05]');
        Observer.Expect('5 closing number 0', '[C03/05/0005]');
        Observer.Expect('5 closing number 1', '[C03/05/0005]');
        Observer.Expect('5 closing number 2', '[03050005CD]');
        Observer.Expect('5 closing number 3', '[C0005/03/05]');
        Observer.Expect('5 closing number 4', '[March C5, 0005]');
        Observer.Expect('5 closing number 5', '[C03050005]');
        Observer.Expect('5 closing number 6', '[C00050305]');
        Observer.Expect('5 closing number 7', '[Mar 5, 0005]');
        Observer.Expect('5 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 closing number 9', '[0005-03-05]');
        Observer.Expect('999 closing number 0', '[C03/05/0999]');
        Observer.Expect('999 closing number 1', '[C03/05/0999]');
        Observer.Expect('999 closing number 2', '[03050999CD]');
        Observer.Expect('999 closing number 3', '[C0999/03/05]');
        Observer.Expect('999 closing number 4', '[March C5, 0999]');
        Observer.Expect('999 closing number 5', '[C03050999]');
        Observer.Expect('999 closing number 6', '[C09990305]');
        Observer.Expect('999 closing number 7', '[Mar 5, 0999]');
        Observer.Expect('999 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 closing number 9', '[0999-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enGB_Callers()
    // CLAIM: Format and GetFilter of a Date in a codeunit and in a report variable that the running report calls, after CurrReport.FormatRegion := 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-GB', 'Callers');
        Observer.Expect('codeunit 1949-03-05', '05/03/1949 05/03/1949');
        Observer.Expect('report variable 1949-03-05', '05/03/1949 05/03/1949');
        Observer.Expect('codeunit 2024-03-05', '05/03/24 05/03/24');
        Observer.Expect('report variable 2024-03-05', '05/03/24 05/03/24');
        Observer.Expect('codeunit 2035-03-05', '05/03/35 05/03/35');
        Observer.Expect('report variable 2035-03-05', '05/03/35 05/03/35');
        Observer.Expect('codeunit 2045-03-05', '05/03/45 05/03/45');
        Observer.Expect('report variable 2045-03-05', '05/03/45 05/03/45');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enGB_XmlPort()
    // CLAIM: an XmlPort that the report runs writes a Date, a DateTime and a Time in the texts of the region, or in the XML form with FormatEvaluate Xml, after CurrReport.FormatRegion := 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-GB', 'XmlPort');
        Observer.Expect('FormatEvaluate Legacy', '<Root><ALTUniversal><D>31/12/1949</D><DT>05/03/24 14:30</DT><T>14:30:15</T></ALTUniversal></Root>');
        Observer.Expect('FormatEvaluate Xml', '<Root><ALTUniversal><D>1949-12-31</D><DT>2024-03-05T14:30:15.5Z</DT><T>14:30:15.123</T></ALTUniversal></Root>');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deDE_Callers()
    // CLAIM: Format and GetFilter of a Date in a codeunit and in a report variable that the running report calls, after CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-DE', 'Callers');
        Observer.Expect('codeunit 1949-03-05', '05.03.1949 05.03.1949');
        Observer.Expect('report variable 1949-03-05', '05.03.1949 05.03.1949');
        Observer.Expect('codeunit 2024-03-05', '05.03.24 05.03.24');
        Observer.Expect('report variable 2024-03-05', '05.03.24 05.03.24');
        Observer.Expect('codeunit 2035-03-05', '05.03.35 05.03.35');
        Observer.Expect('report variable 2035-03-05', '05.03.35 05.03.35');
        Observer.Expect('codeunit 2045-03-05', '05.03.45 05.03.45');
        Observer.Expect('report variable 2045-03-05', '05.03.45 05.03.45');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deDE_XmlPort()
    // CLAIM: an XmlPort that the report runs writes a Date, a DateTime and a Time in the texts of the region, or in the XML form with FormatEvaluate Xml, after CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-DE', 'XmlPort');
        Observer.Expect('FormatEvaluate Legacy', '<Root><ALTUniversal><D>31.12.1949</D><DT>05.03.24 14:30</DT><T>14:30:15</T></ALTUniversal></Root>');
        Observer.Expect('FormatEvaluate Xml', '<Root><ALTUniversal><D>1949-12-31</D><DT>2024-03-05T14:30:15.5Z</DT><T>14:30:15.123</T></ALTUniversal></Root>');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_jaJP_Callers()
    // CLAIM: Format and GetFilter of a Date in a codeunit and in a report variable that the running report calls, after CurrReport.FormatRegion := 'ja-JP'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'ja-JP', 'Callers');
        Observer.Expect('codeunit 1949-03-05', '1949/03/05 1949/03/05');
        Observer.Expect('report variable 1949-03-05', '1949/03/05 1949/03/05');
        Observer.Expect('codeunit 2024-03-05', '24/03/05 24/03/05');
        Observer.Expect('report variable 2024-03-05', '24/03/05 24/03/05');
        Observer.Expect('codeunit 2035-03-05', '35/03/05 35/03/05');
        Observer.Expect('report variable 2035-03-05', '35/03/05 35/03/05');
        Observer.Expect('codeunit 2045-03-05', '45/03/05 45/03/05');
        Observer.Expect('report variable 2045-03-05', '45/03/05 45/03/05');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_jaJP_XmlPort()
    // CLAIM: an XmlPort that the report runs writes a Date, a DateTime and a Time in the texts of the region, or in the XML form with FormatEvaluate Xml, after CurrReport.FormatRegion := 'ja-JP'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'ja-JP', 'XmlPort');
        Observer.Expect('FormatEvaluate Legacy', '<Root><ALTUniversal><D>1949/12/31</D><DT>24/03/05 14:30</DT><T>14:30:15</T></ALTUniversal></Root>');
        Observer.Expect('FormatEvaluate Xml', '<Root><ALTUniversal><D>1949-12-31</D><DT>2024-03-05T14:30:15.5Z</DT><T>14:30:15.123</T></ALTUniversal></Root>');
        Observer.Verify();
    end;

    [Test]
    procedure NoRegion_Callers()
    // CLAIM: Format and GetFilter of a Date in a codeunit and in a report variable that the running report calls, in a report without a region, the control.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, '', 'Callers');
        Observer.Expect('codeunit 1949-03-05', '03/05/1949 03/05/1949');
        Observer.Expect('report variable 1949-03-05', '03/05/1949 03/05/1949');
        Observer.Expect('codeunit 2024-03-05', '03/05/24 03/05/24');
        Observer.Expect('report variable 2024-03-05', '03/05/24 03/05/24');
        Observer.Expect('codeunit 2035-03-05', '03/05/35 03/05/35');
        Observer.Expect('report variable 2035-03-05', '03/05/35 03/05/35');
        Observer.Expect('codeunit 2045-03-05', '03/05/45 03/05/45');
        Observer.Expect('report variable 2045-03-05', '03/05/45 03/05/45');
        Observer.Verify();
    end;

    [Test]
    procedure NoRegion_XmlPort()
    // CLAIM: an XmlPort that the report runs writes a Date, a DateTime and a Time in the texts of the region, or in the XML form with FormatEvaluate Xml, in a report without a region, the control.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, '', 'XmlPort');
        Observer.Expect('FormatEvaluate Legacy', '<Root><ALTUniversal><D>12/31/1949</D><DT>03/05/24 02:30 PM</DT><T> 2:30:15 PM</T></ALTUniversal></Root>');
        Observer.Expect('FormatEvaluate Xml', '<Root><ALTUniversal><D>1949-12-31</D><DT>2024-03-05T14:30:15.5Z</DT><T>14:30:15.123</T></ALTUniversal></Root>');
        Observer.Verify();
    end;

    [Test]
    procedure NoLanguage_deAT_DateNumbers()
    // CLAIM: the format numbers 0 to 9 of a Date, after CurrReport.FormatRegion := 'de-AT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-AT', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31.12.1949]');
        Observer.Expect('1949 number 1', '[31.12.1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949.12.31]');
        Observer.Expect('1949 number 4', '[31. December 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31. Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05.03.24]');
        Observer.Expect('2024 number 1', '[05.03.24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24.03.05]');
        Observer.Expect('2024 number 4', '[5. March 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5. Mar 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01.01.2050]');
        Observer.Expect('2050 number 1', '[01.01.2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050.01.01]');
        Observer.Expect('2050 number 4', '[1. January 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1. Jan 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure NoLanguage_deAT_DateTimeNumbers()
    // CLAIM: the format numbers 0 to 9 of a DateTime, after CurrReport.FormatRegion := 'de-AT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-AT', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31.12.1949 23:59]');
        Observer.Expect('1949 number 1', '[31.12.1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31.12.1949 23:59]');
        Observer.Expect('1949 number 3', '[31.12.1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05.03.24 09:05]');
        Observer.Expect('2024 number 1', '[05.03.24 09:05:07]');
        Observer.Expect('2024 number 2', '[05.03.24 09:05]');
        Observer.Expect('2024 number 3', '[05.03.24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01.01.2050 00:00]');
        Observer.Expect('2050 number 1', '[01.01.2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01.01.2050 00:00]');
        Observer.Expect('2050 number 3', '[01.01.2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure NoLanguage_deAT_TimeNumbers()
    // CLAIM: the format numbers 0 to 9 of a Time, after CurrReport.FormatRegion := 'de-AT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-AT', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure NoLanguage_deAT_ClosingDates()
    // CLAIM: the format numbers 0 to 9 of a closing date, and Format of a Date with a length, after CurrReport.FormatRegion := 'de-AT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-AT', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C31.12.1949]');
        Observer.Expect('1949 number 1', '[C31.12.1949]');
        Observer.Expect('1949 number 2', '[31121949CD]');
        Observer.Expect('1949 number 3', '[C1949.12.31]');
        Observer.Expect('1949 number 4', '[C31. December 1949]');
        Observer.Expect('1949 number 5', '[C31121949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[31. Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C31.12.24]');
        Observer.Expect('2024 number 1', '[C31.12.24]');
        Observer.Expect('2024 number 2', '[311224CD]');
        Observer.Expect('2024 number 3', '[C24.12.31]');
        Observer.Expect('2024 number 4', '[C31. December 2024]');
        Observer.Expect('2024 number 5', '[C311224]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[31. Dec 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C31.12.2050]');
        Observer.Expect('2050 number 1', '[C31.12.2050]');
        Observer.Expect('2050 number 2', '[31122050CD]');
        Observer.Expect('2050 number 3', '[C2050.12.31]');
        Observer.Expect('2050 number 4', '[C31. December 2050]');
        Observer.Expect('2050 number 5', '[C31122050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[31. Dec 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31.]');
        Observer.Expect('1949-12-31 length 8', '[31.12.19]');
        Observer.Expect('1949-12-31 length 9', '[31.12.194]');
        Observer.Expect('1949-12-31 length 10', '[31.12.1949]');
        Observer.Expect('1949-12-31 length 12', '[  31.12.1949]');
        Observer.Expect('1949-12-31 length -3', '[31.]');
        Observer.Expect('1949-12-31 length -12', '[31.12.1949]');
        Observer.Expect('2000-03-05 length 3', '[05.]');
        Observer.Expect('2000-03-05 length 8', '[05.03.00]');
        Observer.Expect('2000-03-05 length 9', '[ 05.03.00]');
        Observer.Expect('2000-03-05 length 10', '[  05.03.00]');
        Observer.Expect('2000-03-05 length 12', '[    05.03.00]');
        Observer.Expect('2000-03-05 length -3', '[05.]');
        Observer.Expect('2000-03-05 length -12', '[05.03.00]');
        Observer.Verify();
    end;

    [Test]
    procedure NoLanguage_esEStradnl_DateNumbers()
    // CLAIM: the format numbers 0 to 9 of a Date, after CurrReport.FormatRegion := 'es-ES_tradnl'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'es-ES_tradnl', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949]');
        Observer.Expect('1949 number 1', '[31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949/12/31]');
        Observer.Expect('1949 number 4', '[31 de December de 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31 de Dec de 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05/03/24]');
        Observer.Expect('2024 number 1', '[05/03/24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24/03/05]');
        Observer.Expect('2024 number 4', '[5 de March de 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5 de Mar de 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01/01/2050]');
        Observer.Expect('2050 number 1', '[01/01/2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050/01/01]');
        Observer.Expect('2050 number 4', '[1 de January de 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1 de Jan de 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure NoLanguage_esEStradnl_DateTimeNumbers()
    // CLAIM: the format numbers 0 to 9 of a DateTime, after CurrReport.FormatRegion := 'es-ES_tradnl'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'es-ES_tradnl', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 1', '[31/12/1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 3', '[31/12/1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05/03/24 09:05]');
        Observer.Expect('2024 number 1', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 2', '[05/03/24 09:05]');
        Observer.Expect('2024 number 3', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 1', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 3', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure NoLanguage_esEStradnl_TimeNumbers()
    // CLAIM: the format numbers 0 to 9 of a Time, after CurrReport.FormatRegion := 'es-ES_tradnl'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'es-ES_tradnl', 'TimeNumbers');
        Observer.Expect('morning number 0', '[ 9:05:07]');
        Observer.Expect('morning number 1', '[ 9:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[ 0:00:00]');
        Observer.Expect('midnight number 1', '[ 0:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure NoLanguage_esEStradnl_ClosingDates()
    // CLAIM: the format numbers 0 to 9 of a closing date, and Format of a Date with a length, after CurrReport.FormatRegion := 'es-ES_tradnl'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'es-ES_tradnl', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C31/12/1949]');
        Observer.Expect('1949 number 1', '[C31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949CD]');
        Observer.Expect('1949 number 3', '[C1949/12/31]');
        Observer.Expect('1949 number 4', '[C31 de December de 1949]');
        Observer.Expect('1949 number 5', '[C31121949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[31 de Dec de 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C31/12/24]');
        Observer.Expect('2024 number 1', '[C31/12/24]');
        Observer.Expect('2024 number 2', '[311224CD]');
        Observer.Expect('2024 number 3', '[C24/12/31]');
        Observer.Expect('2024 number 4', '[C31 de December de 2024]');
        Observer.Expect('2024 number 5', '[C311224]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[31 de Dec de 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C31/12/2050]');
        Observer.Expect('2050 number 1', '[C31/12/2050]');
        Observer.Expect('2050 number 2', '[31122050CD]');
        Observer.Expect('2050 number 3', '[C2050/12/31]');
        Observer.Expect('2050 number 4', '[C31 de December de 2050]');
        Observer.Expect('2050 number 5', '[C31122050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[31 de Dec de 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31/]');
        Observer.Expect('1949-12-31 length 8', '[31/12/19]');
        Observer.Expect('1949-12-31 length 9', '[31/12/194]');
        Observer.Expect('1949-12-31 length 10', '[31/12/1949]');
        Observer.Expect('1949-12-31 length 12', '[  31/12/1949]');
        Observer.Expect('1949-12-31 length -3', '[31/]');
        Observer.Expect('1949-12-31 length -12', '[31/12/1949]');
        Observer.Expect('2000-03-05 length 3', '[05/]');
        Observer.Expect('2000-03-05 length 8', '[05/03/00]');
        Observer.Expect('2000-03-05 length 9', '[ 05/03/00]');
        Observer.Expect('2000-03-05 length 10', '[  05/03/00]');
        Observer.Expect('2000-03-05 length 12', '[    05/03/00]');
        Observer.Expect('2000-03-05 length -3', '[05/]');
        Observer.Expect('2000-03-05 length -12', '[05/03/00]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1033_nlBE_DateNumbers()
    // CLAIM: the format numbers 0 to 9 of a Date, after CurrReport.Language := 1033 and CurrReport.FormatRegion := 'nl-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1033, 'nl-BE', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949]');
        Observer.Expect('1949 number 1', '[31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949/12/31]');
        Observer.Expect('1949 number 4', '[31 December 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31 Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05/03/24]');
        Observer.Expect('2024 number 1', '[05/03/24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24/03/05]');
        Observer.Expect('2024 number 4', '[5 March 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5 Mar 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01/01/2050]');
        Observer.Expect('2050 number 1', '[01/01/2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050/01/01]');
        Observer.Expect('2050 number 4', '[1 January 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1 Jan 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1033_nlBE_DateTimeNumbers()
    // CLAIM: the format numbers 0 to 9 of a DateTime, after CurrReport.Language := 1033 and CurrReport.FormatRegion := 'nl-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1033, 'nl-BE', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 1', '[31/12/1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 3', '[31/12/1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05/03/24 09:05]');
        Observer.Expect('2024 number 1', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 2', '[05/03/24 09:05]');
        Observer.Expect('2024 number 3', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 1', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 3', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1033_nlBE_TimeNumbers()
    // CLAIM: the format numbers 0 to 9 of a Time, after CurrReport.Language := 1033 and CurrReport.FormatRegion := 'nl-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1033, 'nl-BE', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1033_nlBE_ClosingDates()
    // CLAIM: the format numbers 0 to 9 of a closing date, and Format of a Date with a length, after CurrReport.Language := 1033 and CurrReport.FormatRegion := 'nl-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1033, 'nl-BE', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C31/12/1949]');
        Observer.Expect('1949 number 1', '[C31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949CD]');
        Observer.Expect('1949 number 3', '[C1949/12/31]');
        Observer.Expect('1949 number 4', '[C31 December 1949]');
        Observer.Expect('1949 number 5', '[C31121949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[31 Dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C31/12/24]');
        Observer.Expect('2024 number 1', '[C31/12/24]');
        Observer.Expect('2024 number 2', '[311224CD]');
        Observer.Expect('2024 number 3', '[C24/12/31]');
        Observer.Expect('2024 number 4', '[C31 December 2024]');
        Observer.Expect('2024 number 5', '[C311224]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[31 Dec 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C31/12/2050]');
        Observer.Expect('2050 number 1', '[C31/12/2050]');
        Observer.Expect('2050 number 2', '[31122050CD]');
        Observer.Expect('2050 number 3', '[C2050/12/31]');
        Observer.Expect('2050 number 4', '[C31 December 2050]');
        Observer.Expect('2050 number 5', '[C31122050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[31 Dec 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31/]');
        Observer.Expect('1949-12-31 length 8', '[31/12/19]');
        Observer.Expect('1949-12-31 length 9', '[31/12/194]');
        Observer.Expect('1949-12-31 length 10', '[31/12/1949]');
        Observer.Expect('1949-12-31 length 12', '[  31/12/1949]');
        Observer.Expect('1949-12-31 length -3', '[31/]');
        Observer.Expect('1949-12-31 length -12', '[31/12/1949]');
        Observer.Expect('2000-03-05 length 3', '[05/]');
        Observer.Expect('2000-03-05 length 8', '[05/03/00]');
        Observer.Expect('2000-03-05 length 9', '[ 05/03/00]');
        Observer.Expect('2000-03-05 length 10', '[  05/03/00]');
        Observer.Expect('2000-03-05 length 12', '[    05/03/00]');
        Observer.Expect('2000-03-05 length -3', '[05/]');
        Observer.Expect('2000-03-05 length -12', '[05/03/00]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1043_nlBE_DateNumbers()
    // CLAIM: the format numbers 0 to 9 of a Date, after CurrReport.Language := 1043 and CurrReport.FormatRegion := 'nl-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1043, 'nl-BE', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949]');
        Observer.Expect('1949 number 1', '[31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949/12/31]');
        Observer.Expect('1949 number 4', '[31 december 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31 dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05/03/24]');
        Observer.Expect('2024 number 1', '[05/03/24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24/03/05]');
        Observer.Expect('2024 number 4', '[5 maart 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5 mrt 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01/01/2050]');
        Observer.Expect('2050 number 1', '[01/01/2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050/01/01]');
        Observer.Expect('2050 number 4', '[1 januari 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1 jan 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1043_nlBE_DateTimeNumbers()
    // CLAIM: the format numbers 0 to 9 of a DateTime, after CurrReport.Language := 1043 and CurrReport.FormatRegion := 'nl-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1043, 'nl-BE', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 1', '[31/12/1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 3', '[31/12/1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05/03/24 09:05]');
        Observer.Expect('2024 number 1', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 2', '[05/03/24 09:05]');
        Observer.Expect('2024 number 3', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 1', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 3', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1043_nlBE_TimeNumbers()
    // CLAIM: the format numbers 0 to 9 of a Time, after CurrReport.Language := 1043 and CurrReport.FormatRegion := 'nl-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1043, 'nl-BE', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1043_nlBE_ClosingDates()
    // CLAIM: the format numbers 0 to 9 of a closing date, and Format of a Date with a length, after CurrReport.Language := 1043 and CurrReport.FormatRegion := 'nl-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1043, 'nl-BE', 'ClosingDates');
        Observer.Expect('1949 number 0', '[U31/12/1949]');
        Observer.Expect('1949 number 1', '[U31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949UD]');
        Observer.Expect('1949 number 3', '[U1949/12/31]');
        Observer.Expect('1949 number 4', '[U31 december 1949]');
        Observer.Expect('1949 number 5', '[U31121949]');
        Observer.Expect('1949 number 6', '[U19491231]');
        Observer.Expect('1949 number 7', '[31 dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[U31/12/24]');
        Observer.Expect('2024 number 1', '[U31/12/24]');
        Observer.Expect('2024 number 2', '[311224UD]');
        Observer.Expect('2024 number 3', '[U24/12/31]');
        Observer.Expect('2024 number 4', '[U31 december 2024]');
        Observer.Expect('2024 number 5', '[U311224]');
        Observer.Expect('2024 number 6', '[U241231]');
        Observer.Expect('2024 number 7', '[31 dec 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[U31/12/2050]');
        Observer.Expect('2050 number 1', '[U31/12/2050]');
        Observer.Expect('2050 number 2', '[31122050UD]');
        Observer.Expect('2050 number 3', '[U2050/12/31]');
        Observer.Expect('2050 number 4', '[U31 december 2050]');
        Observer.Expect('2050 number 5', '[U31122050]');
        Observer.Expect('2050 number 6', '[U20501231]');
        Observer.Expect('2050 number 7', '[31 dec 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31/]');
        Observer.Expect('1949-12-31 length 8', '[31/12/19]');
        Observer.Expect('1949-12-31 length 9', '[31/12/194]');
        Observer.Expect('1949-12-31 length 10', '[31/12/1949]');
        Observer.Expect('1949-12-31 length 12', '[  31/12/1949]');
        Observer.Expect('1949-12-31 length -3', '[31/]');
        Observer.Expect('1949-12-31 length -12', '[31/12/1949]');
        Observer.Expect('2000-03-05 length 3', '[05/]');
        Observer.Expect('2000-03-05 length 8', '[05/03/00]');
        Observer.Expect('2000-03-05 length 9', '[ 05/03/00]');
        Observer.Expect('2000-03-05 length 10', '[  05/03/00]');
        Observer.Expect('2000-03-05 length 12', '[    05/03/00]');
        Observer.Expect('2000-03-05 length -3', '[05/]');
        Observer.Expect('2000-03-05 length -12', '[05/03/00]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1031_deDE_DateNumbers()
    // CLAIM: the format numbers 0 to 9 of a Date, after CurrReport.Language := 1031 and CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1031, 'de-DE', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31.12.1949]');
        Observer.Expect('1949 number 1', '[31.12.1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949.12.31]');
        Observer.Expect('1949 number 4', '[31. Dezember 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31. Dez 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05.03.24]');
        Observer.Expect('2024 number 1', '[05.03.24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24.03.05]');
        Observer.Expect('2024 number 4', '[5. März 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5. Mrz 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01.01.2050]');
        Observer.Expect('2050 number 1', '[01.01.2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050.01.01]');
        Observer.Expect('2050 number 4', '[1. Januar 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1. Jan 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1031_deDE_DateTimeNumbers()
    // CLAIM: the format numbers 0 to 9 of a DateTime, after CurrReport.Language := 1031 and CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1031, 'de-DE', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31.12.1949 23:59]');
        Observer.Expect('1949 number 1', '[31.12.1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31.12.1949 23:59]');
        Observer.Expect('1949 number 3', '[31.12.1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05.03.24 09:05]');
        Observer.Expect('2024 number 1', '[05.03.24 09:05:07]');
        Observer.Expect('2024 number 2', '[05.03.24 09:05]');
        Observer.Expect('2024 number 3', '[05.03.24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01.01.2050 00:00]');
        Observer.Expect('2050 number 1', '[01.01.2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01.01.2050 00:00]');
        Observer.Expect('2050 number 3', '[01.01.2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1031_deDE_TimeNumbers()
    // CLAIM: the format numbers 0 to 9 of a Time, after CurrReport.Language := 1031 and CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1031, 'de-DE', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1031_deDE_ClosingDates()
    // CLAIM: the format numbers 0 to 9 of a closing date, and Format of a Date with a length, after CurrReport.Language := 1031 and CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1031, 'de-DE', 'ClosingDates');
        Observer.Expect('1949 number 0', '[U31.12.1949]');
        Observer.Expect('1949 number 1', '[U31.12.1949]');
        Observer.Expect('1949 number 2', '[31121949UD]');
        Observer.Expect('1949 number 3', '[U1949.12.31]');
        Observer.Expect('1949 number 4', '[U31. Dezember 1949]');
        Observer.Expect('1949 number 5', '[U31121949]');
        Observer.Expect('1949 number 6', '[U19491231]');
        Observer.Expect('1949 number 7', '[31. Dez 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[U31.12.24]');
        Observer.Expect('2024 number 1', '[U31.12.24]');
        Observer.Expect('2024 number 2', '[311224UD]');
        Observer.Expect('2024 number 3', '[U24.12.31]');
        Observer.Expect('2024 number 4', '[U31. Dezember 2024]');
        Observer.Expect('2024 number 5', '[U311224]');
        Observer.Expect('2024 number 6', '[U241231]');
        Observer.Expect('2024 number 7', '[31. Dez 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[U31.12.2050]');
        Observer.Expect('2050 number 1', '[U31.12.2050]');
        Observer.Expect('2050 number 2', '[31122050UD]');
        Observer.Expect('2050 number 3', '[U2050.12.31]');
        Observer.Expect('2050 number 4', '[U31. Dezember 2050]');
        Observer.Expect('2050 number 5', '[U31122050]');
        Observer.Expect('2050 number 6', '[U20501231]');
        Observer.Expect('2050 number 7', '[31. Dez 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31.]');
        Observer.Expect('1949-12-31 length 8', '[31.12.19]');
        Observer.Expect('1949-12-31 length 9', '[31.12.194]');
        Observer.Expect('1949-12-31 length 10', '[31.12.1949]');
        Observer.Expect('1949-12-31 length 12', '[  31.12.1949]');
        Observer.Expect('1949-12-31 length -3', '[31.]');
        Observer.Expect('1949-12-31 length -12', '[31.12.1949]');
        Observer.Expect('2000-03-05 length 3', '[05.]');
        Observer.Expect('2000-03-05 length 8', '[05.03.00]');
        Observer.Expect('2000-03-05 length 9', '[ 05.03.00]');
        Observer.Expect('2000-03-05 length 10', '[  05.03.00]');
        Observer.Expect('2000-03-05 length 12', '[    05.03.00]');
        Observer.Expect('2000-03-05 length -3', '[05.]');
        Observer.Expect('2000-03-05 length -12', '[05.03.00]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1036_frFR_DateNumbers()
    // CLAIM: the format numbers 0 to 9 of a Date, after CurrReport.Language := 1036 and CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1036, 'fr-FR', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949]');
        Observer.Expect('1949 number 1', '[31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949/12/31]');
        Observer.Expect('1949 number 4', '[31 décembre 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31 déc. 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05/03/24]');
        Observer.Expect('2024 number 1', '[05/03/24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24/03/05]');
        Observer.Expect('2024 number 4', '[5 mars 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5 mars 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01/01/2050]');
        Observer.Expect('2050 number 1', '[01/01/2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050/01/01]');
        Observer.Expect('2050 number 4', '[1 janvier 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1 janv. 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1036_frFR_DateTimeNumbers()
    // CLAIM: the format numbers 0 to 9 of a DateTime, after CurrReport.Language := 1036 and CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1036, 'fr-FR', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 1', '[31/12/1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 3', '[31/12/1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05/03/24 09:05]');
        Observer.Expect('2024 number 1', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 2', '[05/03/24 09:05]');
        Observer.Expect('2024 number 3', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 1', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 3', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1036_frFR_TimeNumbers()
    // CLAIM: the format numbers 0 to 9 of a Time, after CurrReport.Language := 1036 and CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1036, 'fr-FR', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1036_frFR_ClosingDates()
    // CLAIM: the format numbers 0 to 9 of a closing date, and Format of a Date with a length, after CurrReport.Language := 1036 and CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1036, 'fr-FR', 'ClosingDates');
        Observer.Expect('1949 number 0', '[C31/12/1949]');
        Observer.Expect('1949 number 1', '[C31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949CD]');
        Observer.Expect('1949 number 3', '[C1949/12/31]');
        Observer.Expect('1949 number 4', '[C31 décembre 1949]');
        Observer.Expect('1949 number 5', '[C31121949]');
        Observer.Expect('1949 number 6', '[C19491231]');
        Observer.Expect('1949 number 7', '[31 déc. 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[C31/12/24]');
        Observer.Expect('2024 number 1', '[C31/12/24]');
        Observer.Expect('2024 number 2', '[311224CD]');
        Observer.Expect('2024 number 3', '[C24/12/31]');
        Observer.Expect('2024 number 4', '[C31 décembre 2024]');
        Observer.Expect('2024 number 5', '[C311224]');
        Observer.Expect('2024 number 6', '[C241231]');
        Observer.Expect('2024 number 7', '[31 déc. 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[C31/12/2050]');
        Observer.Expect('2050 number 1', '[C31/12/2050]');
        Observer.Expect('2050 number 2', '[31122050CD]');
        Observer.Expect('2050 number 3', '[C2050/12/31]');
        Observer.Expect('2050 number 4', '[C31 décembre 2050]');
        Observer.Expect('2050 number 5', '[C31122050]');
        Observer.Expect('2050 number 6', '[C20501231]');
        Observer.Expect('2050 number 7', '[31 déc. 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31/]');
        Observer.Expect('1949-12-31 length 8', '[31/12/19]');
        Observer.Expect('1949-12-31 length 9', '[31/12/194]');
        Observer.Expect('1949-12-31 length 10', '[31/12/1949]');
        Observer.Expect('1949-12-31 length 12', '[  31/12/1949]');
        Observer.Expect('1949-12-31 length -3', '[31/]');
        Observer.Expect('1949-12-31 length -12', '[31/12/1949]');
        Observer.Expect('2000-03-05 length 3', '[05/]');
        Observer.Expect('2000-03-05 length 8', '[05/03/00]');
        Observer.Expect('2000-03-05 length 9', '[ 05/03/00]');
        Observer.Expect('2000-03-05 length 10', '[  05/03/00]');
        Observer.Expect('2000-03-05 length 12', '[    05/03/00]');
        Observer.Expect('2000-03-05 length -3', '[05/]');
        Observer.Expect('2000-03-05 length -12', '[05/03/00]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1030_daDK_DateNumbers()
    // CLAIM: the format numbers 0 to 9 of a Date, after CurrReport.Language := 1030 and CurrReport.FormatRegion := 'da-DK'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1030, 'da-DK', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31-12-1949]');
        Observer.Expect('1949 number 1', '[31-12-1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949-12-31]');
        Observer.Expect('1949 number 4', '[31. december 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31. dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05-03-24]');
        Observer.Expect('2024 number 1', '[05-03-24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24-03-05]');
        Observer.Expect('2024 number 4', '[5. marts 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5. mar 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01-01-2050]');
        Observer.Expect('2050 number 1', '[01-01-2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050-01-01]');
        Observer.Expect('2050 number 4', '[1. januar 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1. jan 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1030_daDK_DateTimeNumbers()
    // CLAIM: the format numbers 0 to 9 of a DateTime, after CurrReport.Language := 1030 and CurrReport.FormatRegion := 'da-DK'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1030, 'da-DK', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31-12-1949 23:59]');
        Observer.Expect('1949 number 1', '[31-12-1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31-12-1949 23:59]');
        Observer.Expect('1949 number 3', '[31-12-1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05-03-24 09:05]');
        Observer.Expect('2024 number 1', '[05-03-24 09:05:07]');
        Observer.Expect('2024 number 2', '[05-03-24 09:05]');
        Observer.Expect('2024 number 3', '[05-03-24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01-01-2050 00:00]');
        Observer.Expect('2050 number 1', '[01-01-2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01-01-2050 00:00]');
        Observer.Expect('2050 number 3', '[01-01-2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1030_daDK_TimeNumbers()
    // CLAIM: the format numbers 0 to 9 of a Time, after CurrReport.Language := 1030 and CurrReport.FormatRegion := 'da-DK'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1030, 'da-DK', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1030_daDK_ClosingDates()
    // CLAIM: the format numbers 0 to 9 of a closing date, and Format of a Date with a length, after CurrReport.Language := 1030 and CurrReport.FormatRegion := 'da-DK'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1030, 'da-DK', 'ClosingDates');
        Observer.Expect('1949 number 0', '[U31-12-1949]');
        Observer.Expect('1949 number 1', '[U31-12-1949]');
        Observer.Expect('1949 number 2', '[31121949UD]');
        Observer.Expect('1949 number 3', '[U1949-12-31]');
        Observer.Expect('1949 number 4', '[U31. december 1949]');
        Observer.Expect('1949 number 5', '[U31121949]');
        Observer.Expect('1949 number 6', '[U19491231]');
        Observer.Expect('1949 number 7', '[31. dec 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[U31-12-24]');
        Observer.Expect('2024 number 1', '[U31-12-24]');
        Observer.Expect('2024 number 2', '[311224UD]');
        Observer.Expect('2024 number 3', '[U24-12-31]');
        Observer.Expect('2024 number 4', '[U31. december 2024]');
        Observer.Expect('2024 number 5', '[U311224]');
        Observer.Expect('2024 number 6', '[U241231]');
        Observer.Expect('2024 number 7', '[31. dec 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[U31-12-2050]');
        Observer.Expect('2050 number 1', '[U31-12-2050]');
        Observer.Expect('2050 number 2', '[31122050UD]');
        Observer.Expect('2050 number 3', '[U2050-12-31]');
        Observer.Expect('2050 number 4', '[U31. december 2050]');
        Observer.Expect('2050 number 5', '[U31122050]');
        Observer.Expect('2050 number 6', '[U20501231]');
        Observer.Expect('2050 number 7', '[31. dec 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31-]');
        Observer.Expect('1949-12-31 length 8', '[31-12-19]');
        Observer.Expect('1949-12-31 length 9', '[31-12-194]');
        Observer.Expect('1949-12-31 length 10', '[31-12-1949]');
        Observer.Expect('1949-12-31 length 12', '[  31-12-1949]');
        Observer.Expect('1949-12-31 length -3', '[31-]');
        Observer.Expect('1949-12-31 length -12', '[31-12-1949]');
        Observer.Expect('2000-03-05 length 3', '[05-]');
        Observer.Expect('2000-03-05 length 8', '[05-03-00]');
        Observer.Expect('2000-03-05 length 9', '[ 05-03-00]');
        Observer.Expect('2000-03-05 length 10', '[  05-03-00]');
        Observer.Expect('2000-03-05 length 12', '[    05-03-00]');
        Observer.Expect('2000-03-05 length -3', '[05-]');
        Observer.Expect('2000-03-05 length -12', '[05-03-00]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1031_frFR_DateNumbers()
    // CLAIM: the format numbers 0 to 9 of a Date, after CurrReport.Language := 1031 and CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1031, 'fr-FR', 'DateNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949]');
        Observer.Expect('1949 number 1', '[31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949D]');
        Observer.Expect('1949 number 3', '[1949/12/31]');
        Observer.Expect('1949 number 4', '[31 Dezember 1949]');
        Observer.Expect('1949 number 5', '[31121949]');
        Observer.Expect('1949 number 6', '[19491231]');
        Observer.Expect('1949 number 7', '[31 Dez 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[05/03/24]');
        Observer.Expect('2024 number 1', '[05/03/24]');
        Observer.Expect('2024 number 2', '[050324D]');
        Observer.Expect('2024 number 3', '[24/03/05]');
        Observer.Expect('2024 number 4', '[5 März 2024]');
        Observer.Expect('2024 number 5', '[050324]');
        Observer.Expect('2024 number 6', '[240305]');
        Observer.Expect('2024 number 7', '[ 5 Mrz 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-03-05]');
        Observer.Expect('2050 number 0', '[01/01/2050]');
        Observer.Expect('2050 number 1', '[01/01/2050]');
        Observer.Expect('2050 number 2', '[01012050D]');
        Observer.Expect('2050 number 3', '[2050/01/01]');
        Observer.Expect('2050 number 4', '[1 Januar 2050]');
        Observer.Expect('2050 number 5', '[01012050]');
        Observer.Expect('2050 number 6', '[20500101]');
        Observer.Expect('2050 number 7', '[ 1 Jan 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-01-01]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1031_frFR_DateTimeNumbers()
    // CLAIM: the format numbers 0 to 9 of a DateTime, after CurrReport.Language := 1031 and CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1031, 'fr-FR', 'DateTimeNumbers');
        Observer.Expect('1949 number 0', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 1', '[31/12/1949 23:59:59,123]');
        Observer.Expect('1949 number 2', '[31/12/1949 23:59]');
        Observer.Expect('1949 number 3', '[31/12/1949 23:59:59]');
        Observer.Expect('1949 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('1949 number 9', '[1949-12-31T23:59:59.123Z]');
        Observer.Expect('2024 number 0', '[05/03/24 09:05]');
        Observer.Expect('2024 number 1', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 2', '[05/03/24 09:05]');
        Observer.Expect('2024 number 3', '[05/03/24 09:05:07]');
        Observer.Expect('2024 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2024 number 9', '[2024-03-05T09:05:07Z]');
        Observer.Expect('2050 number 0', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 1', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 2', '[01/01/2050 00:00]');
        Observer.Expect('2050 number 3', '[01/01/2050 00:00:00]');
        Observer.Expect('2050 number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''DateTime''.');
        Observer.Expect('2050 number 9', '[2050-01-01T00:00:00Z]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1031_frFR_TimeNumbers()
    // CLAIM: the format numbers 0 to 9 of a Time, after CurrReport.Language := 1031 and CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1031, 'fr-FR', 'TimeNumbers');
        Observer.Expect('morning number 0', '[09:05:07]');
        Observer.Expect('morning number 1', '[09:05:07]');
        Observer.Expect('morning number 2', '[090507T]');
        Observer.Expect('morning number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('morning number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('morning number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('morning number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('morning number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('morning number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('morning number 9', '[09:05:07]');
        Observer.Expect('afternoon number 0', '[14:30:15]');
        Observer.Expect('afternoon number 1', '[14:30:15,123]');
        Observer.Expect('afternoon number 2', '[143015.123T]');
        Observer.Expect('afternoon number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('afternoon number 9', '[14:30:15.123]');
        Observer.Expect('midnight number 0', '[00:00:00]');
        Observer.Expect('midnight number 1', '[00:00:00]');
        Observer.Expect('midnight number 2', '[000000T]');
        Observer.Expect('midnight number 3', 'error InvalidStandardFormat Standard format number 3 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 4', 'error InvalidStandardFormat Standard format number 4 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 5', 'error InvalidStandardFormat Standard format number 5 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 6', 'error InvalidStandardFormat Standard format number 6 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 7', 'error InvalidStandardFormat Standard format number 7 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Time''.');
        Observer.Expect('midnight number 9', '[00:00:00]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1031_frFR_ClosingDates()
    // CLAIM: the format numbers 0 to 9 of a closing date, and Format of a Date with a length, after CurrReport.Language := 1031 and CurrReport.FormatRegion := 'fr-FR'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1031, 'fr-FR', 'ClosingDates');
        Observer.Expect('1949 number 0', '[U31/12/1949]');
        Observer.Expect('1949 number 1', '[U31/12/1949]');
        Observer.Expect('1949 number 2', '[31121949UD]');
        Observer.Expect('1949 number 3', '[U1949/12/31]');
        Observer.Expect('1949 number 4', '[U31 Dezember 1949]');
        Observer.Expect('1949 number 5', '[U31121949]');
        Observer.Expect('1949 number 6', '[U19491231]');
        Observer.Expect('1949 number 7', '[31 Dez 1949]');
        Observer.Expect('1949 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1949 number 9', '[1949-12-31]');
        Observer.Expect('2024 number 0', '[U31/12/24]');
        Observer.Expect('2024 number 1', '[U31/12/24]');
        Observer.Expect('2024 number 2', '[311224UD]');
        Observer.Expect('2024 number 3', '[U24/12/31]');
        Observer.Expect('2024 number 4', '[U31 Dezember 2024]');
        Observer.Expect('2024 number 5', '[U311224]');
        Observer.Expect('2024 number 6', '[U241231]');
        Observer.Expect('2024 number 7', '[31 Dez 2024]');
        Observer.Expect('2024 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2024 number 9', '[2024-12-31]');
        Observer.Expect('2050 number 0', '[U31/12/2050]');
        Observer.Expect('2050 number 1', '[U31/12/2050]');
        Observer.Expect('2050 number 2', '[31122050UD]');
        Observer.Expect('2050 number 3', '[U2050/12/31]');
        Observer.Expect('2050 number 4', '[U31 Dezember 2050]');
        Observer.Expect('2050 number 5', '[U31122050]');
        Observer.Expect('2050 number 6', '[U20501231]');
        Observer.Expect('2050 number 7', '[31 Dez 2050]');
        Observer.Expect('2050 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('2050 number 9', '[2050-12-31]');
        Observer.Expect('1949-12-31 length 3', '[31/]');
        Observer.Expect('1949-12-31 length 8', '[31/12/19]');
        Observer.Expect('1949-12-31 length 9', '[31/12/194]');
        Observer.Expect('1949-12-31 length 10', '[31/12/1949]');
        Observer.Expect('1949-12-31 length 12', '[  31/12/1949]');
        Observer.Expect('1949-12-31 length -3', '[31/]');
        Observer.Expect('1949-12-31 length -12', '[31/12/1949]');
        Observer.Expect('2000-03-05 length 3', '[05/]');
        Observer.Expect('2000-03-05 length 8', '[05/03/00]');
        Observer.Expect('2000-03-05 length 9', '[ 05/03/00]');
        Observer.Expect('2000-03-05 length 10', '[  05/03/00]');
        Observer.Expect('2000-03-05 length 12', '[    05/03/00]');
        Observer.Expect('2000-03-05 length -3', '[05/]');
        Observer.Expect('2000-03-05 length -12', '[05/03/00]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang3079_deAT_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, after CurrReport.Language := 3079 and CurrReport.FormatRegion := 'de-AT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 3079, 'de-AT', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '05.03.1949 # Date Field: 05.03.1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-05-03 1949-05-03 03.05.1949');
        Observer.Expect('2024-03-05 texts', '05.03.24 # Date Field: 05.03.24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 05.03.24');
        Observer.Expect('2031-03-05 texts', '05.03.31 # Date Field: 05.03.31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 05.03.31');
        Observer.Expect('2035-03-05 texts', '05.03.35 # Date Field: 05.03.35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 05.03.35');
        Observer.Expect('2038-12-13 texts', '13.12.38 # Date Field: 13.12.38 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 13.12.38');
        Observer.Expect('2039-03-05 texts', '05.03.39 # Date Field: 05.03.39 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 05.03.39');
        Observer.Expect('2049-03-05 texts', '05.03.49 # Date Field: 05.03.49 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 05.03.49');
        Observer.Expect('2050-03-05 texts', '05.03.2050 # Date Field: 05.03.2050 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-05-03 2050-05-03 03.05.2050');
        Observer.Expect('closing 2024 texts', 'U31.12.24 # Date Field: U31.12.24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 U31.12.24');
        Observer.Expect('closing 2035 texts', 'U31.12.35 # Date Field: U31.12.35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 U31.12.35');
        Observer.Expect('closing 1949 texts', 'U31.12.1949 # Date Field: U31.12.1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 U31.12.1949');
        Observer.Expect('range texts', '05.03.24..07.04.35 # Date Field: 05.03.24..07.04.35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 05.03.24..07.04.35');
        Observer.Verify();
    end;

    [Test]
    procedure Lang3079_deAT_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, after CurrReport.Language := 3079 and CurrReport.FormatRegion := 'de-AT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 3079, 'de-AT', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '05.03.35 14:30 # DateTime Field: 05.03.35 14:30');
        Observer.Expect('DateTime minute read back', 'Ja 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '05.03.35 14:30:15,123 # DateTime Field: 05.03.35 14:30:15,123');
        Observer.Expect('DateTime milliseconds read back', 'Ja 2035-03-05');
        Observer.Expect('DateTime half a second texts', '05.03.24 09:05:07,5 # DateTime Field: 05.03.24 09:05:07,5');
        Observer.Expect('DateTime half a second read back', 'Ja 2024-03-05');
        Observer.Expect('DateTime last second texts', '05.03.24 23:59:59 # DateTime Field: 05.03.24 23:59:59');
        Observer.Expect('DateTime last second read back', 'Ja 2024-03-05');
        Observer.Expect('Time second texts', '09:05:07 # Time Field: 09:05:07 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', '14:30:15,123 # Time Field: 14:30:15,123 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', '09:05:07,5 # Time Field: 09:05:07,5 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure Lang3079_deAT_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, after CurrReport.Language := 3079 and CurrReport.FormatRegion := 'de-AT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 3079, 'de-AT', 'Milliseconds');
        Observer.Expect('14:30:15.5', '14:30:15 # 14:30:15,5 # 143015.5T # 05.03.24 14:30 # 05.03.24 14:30:15,5 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05.03.24 14:30 # 05.03.24 14:30:15,12 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.05', '14:30:15 # 14:30:15,05 # 143015.05T # 05.03.24 14:30 # 05.03.24 14:30:15,05 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.007', '14:30:15 # 14:30:15,007 # 143015.007T # 05.03.24 14:30 # 05.03.24 14:30:15,007 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05.03.24 14:30 # 05.03.24 14:30:15,12 # 05.03.24 14:30:15');
        Observer.Expect('00:00:00.001', '00:00:00 # 00:00:00,001 # 000000.001T # 05.03.24 00:00 # 05.03.24 00:00:00,001 # 05.03.24 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Lang3079_deAT_OldYears()
    // CLAIM: the format numbers 0 to 9 of a Date in the years 5, 999, 1000 and 9999 and of closing dates in 5 and 999, after CurrReport.Language := 3079 and CurrReport.FormatRegion := 'de-AT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 3079, 'de-AT', 'OldYears');
        Observer.Expect('5 number 0', '[05.03.0005]');
        Observer.Expect('5 number 1', '[05.03.0005]');
        Observer.Expect('5 number 2', '[05030005D]');
        Observer.Expect('5 number 3', '[0005.03.05]');
        Observer.Expect('5 number 4', '[5. März 0005]');
        Observer.Expect('5 number 5', '[05030005]');
        Observer.Expect('5 number 6', '[00050305]');
        Observer.Expect('5 number 7', '[ 5. März 0005]');
        Observer.Expect('5 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 number 9', '[0005-03-05]');
        Observer.Expect('999 number 0', '[05.03.0999]');
        Observer.Expect('999 number 1', '[05.03.0999]');
        Observer.Expect('999 number 2', '[05030999D]');
        Observer.Expect('999 number 3', '[0999.03.05]');
        Observer.Expect('999 number 4', '[5. März 0999]');
        Observer.Expect('999 number 5', '[05030999]');
        Observer.Expect('999 number 6', '[09990305]');
        Observer.Expect('999 number 7', '[ 5. März 0999]');
        Observer.Expect('999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 number 9', '[0999-03-05]');
        Observer.Expect('1000 number 0', '[05.03.1000]');
        Observer.Expect('1000 number 1', '[05.03.1000]');
        Observer.Expect('1000 number 2', '[05031000D]');
        Observer.Expect('1000 number 3', '[1000.03.05]');
        Observer.Expect('1000 number 4', '[5. März 1000]');
        Observer.Expect('1000 number 5', '[05031000]');
        Observer.Expect('1000 number 6', '[10000305]');
        Observer.Expect('1000 number 7', '[ 5. März 1000]');
        Observer.Expect('1000 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1000 number 9', '[1000-03-05]');
        Observer.Expect('9999 number 0', '[05.03.9999]');
        Observer.Expect('9999 number 1', '[05.03.9999]');
        Observer.Expect('9999 number 2', '[05039999D]');
        Observer.Expect('9999 number 3', '[9999.03.05]');
        Observer.Expect('9999 number 4', '[5. März 9999]');
        Observer.Expect('9999 number 5', '[05039999]');
        Observer.Expect('9999 number 6', '[99990305]');
        Observer.Expect('9999 number 7', '[ 5. März 9999]');
        Observer.Expect('9999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('9999 number 9', '[9999-03-05]');
        Observer.Expect('5 closing number 0', '[U05.03.0005]');
        Observer.Expect('5 closing number 1', '[U05.03.0005]');
        Observer.Expect('5 closing number 2', '[05030005UD]');
        Observer.Expect('5 closing number 3', '[U0005.03.05]');
        Observer.Expect('5 closing number 4', '[U5. März 0005]');
        Observer.Expect('5 closing number 5', '[U05030005]');
        Observer.Expect('5 closing number 6', '[U00050305]');
        Observer.Expect('5 closing number 7', '[ 5. März 0005]');
        Observer.Expect('5 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 closing number 9', '[0005-03-05]');
        Observer.Expect('999 closing number 0', '[U05.03.0999]');
        Observer.Expect('999 closing number 1', '[U05.03.0999]');
        Observer.Expect('999 closing number 2', '[05030999UD]');
        Observer.Expect('999 closing number 3', '[U0999.03.05]');
        Observer.Expect('999 closing number 4', '[U5. März 0999]');
        Observer.Expect('999 closing number 5', '[U05030999]');
        Observer.Expect('999 closing number 6', '[U09990305]');
        Observer.Expect('999 closing number 7', '[ 5. März 0999]');
        Observer.Expect('999 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 closing number 9', '[0999-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang3079_deAT_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, after CurrReport.Language := 3079 and CurrReport.FormatRegion := 'de-AT'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 3079, 'de-AT', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 1', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 2', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 3', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 number 4', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 number 5', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 6', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 number 7', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 both ways number 0', 'true 1949-05-03 03.05.1949');
        Observer.Expect('1949 both ways number 1', 'true 1949-05-03 03.05.1949');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 05.03.1949');
        Observer.Expect('1949 both ways number 3', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 both ways number 4', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 05.03.1949');
        Observer.Expect('1949 both ways number 6', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 both ways number 7', 'false 2020-02-02 02.02.20');
        Observer.Expect('2024 number 0', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 1', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 2', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 3', 'true 2005-03-24 24.03.05');
        Observer.Expect('2024 number 4', 'false 2020-02-02 02.02.20');
        Observer.Expect('2024 number 5', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 6', 'true 2005-03-24 24.03.05');
        Observer.Expect('2024 number 7', 'false 2020-02-02 02.02.20');
        Observer.Expect('2050 number 0', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 1', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 2', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 3', 'false 2020-02-02 02.02.20');
        Observer.Expect('2050 number 4', 'false 2020-02-02 02.02.20');
        Observer.Expect('2050 number 5', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 6', 'false 2020-02-02 02.02.20');
        Observer.Expect('2050 number 7', 'false 2020-02-02 02.02.20');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 U31.12.24');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 U31.12.24');
        Observer.Expect('closing 2024 number 2', 'true 2024-12-31 31.12.24');
        Observer.Expect('closing 2024 number 3', 'true 2031-12-24 U24.12.31');
        Observer.Expect('closing 2024 number 4', 'false 2020-02-02 02.02.20');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 U31.12.24');
        Observer.Expect('closing 2024 number 6', 'true 2031-12-24 U24.12.31');
        Observer.Expect('closing 2024 number 7', 'false 2020-02-02 02.02.20');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1034_esEStradnl_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, after CurrReport.Language := 1034 and CurrReport.FormatRegion := 'es-ES_tradnl'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1034, 'es-ES_tradnl', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '05/03/1949 # Date Field: 05/03/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-05-03 1949-05-03 03/05/1949');
        Observer.Expect('2024-03-05 texts', '05/03/24 # Date Field: 05/03/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 05/03/24');
        Observer.Expect('2031-03-05 texts', '05/03/31 # Date Field: 05/03/31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 05/03/31');
        Observer.Expect('2035-03-05 texts', '05/03/35 # Date Field: 05/03/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 05/03/35');
        Observer.Expect('2038-12-13 texts', '13/12/38 # Date Field: 13/12/38 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 13/12/38');
        Observer.Expect('2039-03-05 texts', '05/03/39 # Date Field: 05/03/39 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 05/03/39');
        Observer.Expect('2049-03-05 texts', '05/03/49 # Date Field: 05/03/49 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 05/03/49');
        Observer.Expect('2050-03-05 texts', '05/03/2050 # Date Field: 05/03/2050 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-05-03 2050-05-03 03/05/2050');
        Observer.Expect('closing 2024 texts', 'U31/12/24 # Date Field: U31/12/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 U31/12/24');
        Observer.Expect('closing 2035 texts', 'U31/12/35 # Date Field: U31/12/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 U31/12/35');
        Observer.Expect('closing 1949 texts', 'U31/12/1949 # Date Field: U31/12/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 U31/12/1949');
        Observer.Expect('range texts', '05/03/24..07/04/35 # Date Field: 05/03/24..07/04/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 05/03/24..07/04/35');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1034_esEStradnl_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, after CurrReport.Language := 1034 and CurrReport.FormatRegion := 'es-ES_tradnl'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1034, 'es-ES_tradnl', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '05/03/35 14:30 # DateTime Field: 05/03/35 14:30');
        Observer.Expect('DateTime minute read back', 'Sí 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '05/03/35 14:30:15,123 # DateTime Field: 05/03/35 14:30:15,123');
        Observer.Expect('DateTime milliseconds read back', 'Sí 2035-03-05');
        Observer.Expect('DateTime half a second texts', '05/03/24 09:05:07,5 # DateTime Field: 05/03/24 09:05:07,5');
        Observer.Expect('DateTime half a second read back', 'Sí 2024-03-05');
        Observer.Expect('DateTime last second texts', '05/03/24 23:59:59 # DateTime Field: 05/03/24 23:59:59');
        Observer.Expect('DateTime last second read back', 'Sí 2024-03-05');
        Observer.Expect('Time second texts', ' 9:05:07 # Time Field:  9:05:07 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', '14:30:15,123 # Time Field: 14:30:15,123 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', ' 9:05:07,5 # Time Field:  9:05:07,5 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1034_esEStradnl_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, after CurrReport.Language := 1034 and CurrReport.FormatRegion := 'es-ES_tradnl'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1034, 'es-ES_tradnl', 'Milliseconds');
        Observer.Expect('14:30:15.5', '14:30:15 # 14:30:15,5 # 143015.5T # 05/03/24 14:30 # 05/03/24 14:30:15,5 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05/03/24 14:30 # 05/03/24 14:30:15,12 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.05', '14:30:15 # 14:30:15,05 # 143015.05T # 05/03/24 14:30 # 05/03/24 14:30:15,05 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.007', '14:30:15 # 14:30:15,007 # 143015.007T # 05/03/24 14:30 # 05/03/24 14:30:15,007 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05/03/24 14:30 # 05/03/24 14:30:15,12 # 05/03/24 14:30:15');
        Observer.Expect('00:00:00.001', ' 0:00:00 #  0:00:00,001 # 000000.001T # 05/03/24 00:00 # 05/03/24 00:00:00,001 # 05/03/24 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1034_esEStradnl_OldYears()
    // CLAIM: the format numbers 0 to 9 of a Date in the years 5, 999, 1000 and 9999 and of closing dates in 5 and 999, after CurrReport.Language := 1034 and CurrReport.FormatRegion := 'es-ES_tradnl'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1034, 'es-ES_tradnl', 'OldYears');
        Observer.Expect('5 number 0', '[05/03/0005]');
        Observer.Expect('5 number 1', '[05/03/0005]');
        Observer.Expect('5 number 2', '[05030005D]');
        Observer.Expect('5 number 3', '[0005/03/05]');
        Observer.Expect('5 number 4', '[5 de marzo de 0005]');
        Observer.Expect('5 number 5', '[05030005]');
        Observer.Expect('5 number 6', '[00050305]');
        Observer.Expect('5 number 7', '[ 5 de mar. de 0005]');
        Observer.Expect('5 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 number 9', '[0005-03-05]');
        Observer.Expect('999 number 0', '[05/03/0999]');
        Observer.Expect('999 number 1', '[05/03/0999]');
        Observer.Expect('999 number 2', '[05030999D]');
        Observer.Expect('999 number 3', '[0999/03/05]');
        Observer.Expect('999 number 4', '[5 de marzo de 0999]');
        Observer.Expect('999 number 5', '[05030999]');
        Observer.Expect('999 number 6', '[09990305]');
        Observer.Expect('999 number 7', '[ 5 de mar. de 0999]');
        Observer.Expect('999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 number 9', '[0999-03-05]');
        Observer.Expect('1000 number 0', '[05/03/1000]');
        Observer.Expect('1000 number 1', '[05/03/1000]');
        Observer.Expect('1000 number 2', '[05031000D]');
        Observer.Expect('1000 number 3', '[1000/03/05]');
        Observer.Expect('1000 number 4', '[5 de marzo de 1000]');
        Observer.Expect('1000 number 5', '[05031000]');
        Observer.Expect('1000 number 6', '[10000305]');
        Observer.Expect('1000 number 7', '[ 5 de mar. de 1000]');
        Observer.Expect('1000 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1000 number 9', '[1000-03-05]');
        Observer.Expect('9999 number 0', '[05/03/9999]');
        Observer.Expect('9999 number 1', '[05/03/9999]');
        Observer.Expect('9999 number 2', '[05039999D]');
        Observer.Expect('9999 number 3', '[9999/03/05]');
        Observer.Expect('9999 number 4', '[5 de marzo de 9999]');
        Observer.Expect('9999 number 5', '[05039999]');
        Observer.Expect('9999 number 6', '[99990305]');
        Observer.Expect('9999 number 7', '[ 5 de mar. de 9999]');
        Observer.Expect('9999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('9999 number 9', '[9999-03-05]');
        Observer.Expect('5 closing number 0', '[U05/03/0005]');
        Observer.Expect('5 closing number 1', '[U05/03/0005]');
        Observer.Expect('5 closing number 2', '[05030005UD]');
        Observer.Expect('5 closing number 3', '[U0005/03/05]');
        Observer.Expect('5 closing number 4', '[U5 de marzo de 0005]');
        Observer.Expect('5 closing number 5', '[U05030005]');
        Observer.Expect('5 closing number 6', '[U00050305]');
        Observer.Expect('5 closing number 7', '[ 5 de mar. de 0005]');
        Observer.Expect('5 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 closing number 9', '[0005-03-05]');
        Observer.Expect('999 closing number 0', '[U05/03/0999]');
        Observer.Expect('999 closing number 1', '[U05/03/0999]');
        Observer.Expect('999 closing number 2', '[05030999UD]');
        Observer.Expect('999 closing number 3', '[U0999/03/05]');
        Observer.Expect('999 closing number 4', '[U5 de marzo de 0999]');
        Observer.Expect('999 closing number 5', '[U05030999]');
        Observer.Expect('999 closing number 6', '[U09990305]');
        Observer.Expect('999 closing number 7', '[ 5 de mar. de 0999]');
        Observer.Expect('999 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 closing number 9', '[0999-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang1034_esEStradnl_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, after CurrReport.Language := 1034 and CurrReport.FormatRegion := 'es-ES_tradnl'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 1034, 'es-ES_tradnl', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 1', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 2', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 5', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 0', 'true 1949-05-03 03/05/1949');
        Observer.Expect('1949 both ways number 1', 'true 1949-05-03 03/05/1949');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('2024 number 0', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 1', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 2', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 3', 'true 2005-03-24 24/03/05');
        Observer.Expect('2024 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('2024 number 5', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 6', 'true 2005-03-24 24/03/05');
        Observer.Expect('2024 number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 0', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 1', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 2', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 5', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 U31/12/24');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 U31/12/24');
        Observer.Expect('closing 2024 number 2', 'true 2024-12-31 31/12/24');
        Observer.Expect('closing 2024 number 3', 'true 2031-12-24 U24/12/31');
        Observer.Expect('closing 2024 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 U31/12/24');
        Observer.Expect('closing 2024 number 6', 'true 2031-12-24 U24/12/31');
        Observer.Expect('closing 2024 number 7', 'false 2020-02-02 02/02/20');
        Observer.Verify();
    end;

    [Test]
    procedure Lang2067_nlBE_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, after CurrReport.Language := 2067 and CurrReport.FormatRegion := 'nl-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2067, 'nl-BE', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '05/03/1949 # Date Field: 05/03/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-05-03 1949-05-03 03/05/1949');
        Observer.Expect('2024-03-05 texts', '05/03/24 # Date Field: 05/03/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 05/03/24');
        Observer.Expect('2031-03-05 texts', '05/03/31 # Date Field: 05/03/31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 05/03/31');
        Observer.Expect('2035-03-05 texts', '05/03/35 # Date Field: 05/03/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 05/03/35');
        Observer.Expect('2038-12-13 texts', '13/12/38 # Date Field: 13/12/38 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 13/12/38');
        Observer.Expect('2039-03-05 texts', '05/03/39 # Date Field: 05/03/39 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 05/03/39');
        Observer.Expect('2049-03-05 texts', '05/03/49 # Date Field: 05/03/49 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 05/03/49');
        Observer.Expect('2050-03-05 texts', '05/03/2050 # Date Field: 05/03/2050 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-05-03 2050-05-03 03/05/2050');
        Observer.Expect('closing 2024 texts', 'U31/12/24 # Date Field: U31/12/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 U31/12/24');
        Observer.Expect('closing 2035 texts', 'U31/12/35 # Date Field: U31/12/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 U31/12/35');
        Observer.Expect('closing 1949 texts', 'U31/12/1949 # Date Field: U31/12/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 U31/12/1949');
        Observer.Expect('range texts', '05/03/24..07/04/35 # Date Field: 05/03/24..07/04/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 05/03/24..07/04/35');
        Observer.Verify();
    end;

    [Test]
    procedure Lang2067_nlBE_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, after CurrReport.Language := 2067 and CurrReport.FormatRegion := 'nl-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2067, 'nl-BE', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '05/03/35 14:30 # DateTime Field: 05/03/35 14:30');
        Observer.Expect('DateTime minute read back', 'Ja 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '05/03/35 14:30:15,123 # DateTime Field: 05/03/35 14:30:15,123');
        Observer.Expect('DateTime milliseconds read back', 'Ja 2035-03-05');
        Observer.Expect('DateTime half a second texts', '05/03/24 09:05:07,5 # DateTime Field: 05/03/24 09:05:07,5');
        Observer.Expect('DateTime half a second read back', 'Ja 2024-03-05');
        Observer.Expect('DateTime last second texts', '05/03/24 23:59:59 # DateTime Field: 05/03/24 23:59:59');
        Observer.Expect('DateTime last second read back', 'Ja 2024-03-05');
        Observer.Expect('Time second texts', '09:05:07 # Time Field: 09:05:07 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', '14:30:15,123 # Time Field: 14:30:15,123 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', '09:05:07,5 # Time Field: 09:05:07,5 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure Lang2067_nlBE_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, after CurrReport.Language := 2067 and CurrReport.FormatRegion := 'nl-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2067, 'nl-BE', 'Milliseconds');
        Observer.Expect('14:30:15.5', '14:30:15 # 14:30:15,5 # 143015.5T # 05/03/24 14:30 # 05/03/24 14:30:15,5 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05/03/24 14:30 # 05/03/24 14:30:15,12 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.05', '14:30:15 # 14:30:15,05 # 143015.05T # 05/03/24 14:30 # 05/03/24 14:30:15,05 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.007', '14:30:15 # 14:30:15,007 # 143015.007T # 05/03/24 14:30 # 05/03/24 14:30:15,007 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05/03/24 14:30 # 05/03/24 14:30:15,12 # 05/03/24 14:30:15');
        Observer.Expect('00:00:00.001', '00:00:00 # 00:00:00,001 # 000000.001T # 05/03/24 00:00 # 05/03/24 00:00:00,001 # 05/03/24 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Lang2067_nlBE_OldYears()
    // CLAIM: the format numbers 0 to 9 of a Date in the years 5, 999, 1000 and 9999 and of closing dates in 5 and 999, after CurrReport.Language := 2067 and CurrReport.FormatRegion := 'nl-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2067, 'nl-BE', 'OldYears');
        Observer.Expect('5 number 0', '[05/03/0005]');
        Observer.Expect('5 number 1', '[05/03/0005]');
        Observer.Expect('5 number 2', '[05030005D]');
        Observer.Expect('5 number 3', '[0005/03/05]');
        Observer.Expect('5 number 4', '[5 maart 0005]');
        Observer.Expect('5 number 5', '[05030005]');
        Observer.Expect('5 number 6', '[00050305]');
        Observer.Expect('5 number 7', '[ 5 mrt 0005]');
        Observer.Expect('5 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 number 9', '[0005-03-05]');
        Observer.Expect('999 number 0', '[05/03/0999]');
        Observer.Expect('999 number 1', '[05/03/0999]');
        Observer.Expect('999 number 2', '[05030999D]');
        Observer.Expect('999 number 3', '[0999/03/05]');
        Observer.Expect('999 number 4', '[5 maart 0999]');
        Observer.Expect('999 number 5', '[05030999]');
        Observer.Expect('999 number 6', '[09990305]');
        Observer.Expect('999 number 7', '[ 5 mrt 0999]');
        Observer.Expect('999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 number 9', '[0999-03-05]');
        Observer.Expect('1000 number 0', '[05/03/1000]');
        Observer.Expect('1000 number 1', '[05/03/1000]');
        Observer.Expect('1000 number 2', '[05031000D]');
        Observer.Expect('1000 number 3', '[1000/03/05]');
        Observer.Expect('1000 number 4', '[5 maart 1000]');
        Observer.Expect('1000 number 5', '[05031000]');
        Observer.Expect('1000 number 6', '[10000305]');
        Observer.Expect('1000 number 7', '[ 5 mrt 1000]');
        Observer.Expect('1000 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1000 number 9', '[1000-03-05]');
        Observer.Expect('9999 number 0', '[05/03/9999]');
        Observer.Expect('9999 number 1', '[05/03/9999]');
        Observer.Expect('9999 number 2', '[05039999D]');
        Observer.Expect('9999 number 3', '[9999/03/05]');
        Observer.Expect('9999 number 4', '[5 maart 9999]');
        Observer.Expect('9999 number 5', '[05039999]');
        Observer.Expect('9999 number 6', '[99990305]');
        Observer.Expect('9999 number 7', '[ 5 mrt 9999]');
        Observer.Expect('9999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('9999 number 9', '[9999-03-05]');
        Observer.Expect('5 closing number 0', '[U05/03/0005]');
        Observer.Expect('5 closing number 1', '[U05/03/0005]');
        Observer.Expect('5 closing number 2', '[05030005UD]');
        Observer.Expect('5 closing number 3', '[U0005/03/05]');
        Observer.Expect('5 closing number 4', '[U5 maart 0005]');
        Observer.Expect('5 closing number 5', '[U05030005]');
        Observer.Expect('5 closing number 6', '[U00050305]');
        Observer.Expect('5 closing number 7', '[ 5 mrt 0005]');
        Observer.Expect('5 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 closing number 9', '[0005-03-05]');
        Observer.Expect('999 closing number 0', '[U05/03/0999]');
        Observer.Expect('999 closing number 1', '[U05/03/0999]');
        Observer.Expect('999 closing number 2', '[05030999UD]');
        Observer.Expect('999 closing number 3', '[U0999/03/05]');
        Observer.Expect('999 closing number 4', '[U5 maart 0999]');
        Observer.Expect('999 closing number 5', '[U05030999]');
        Observer.Expect('999 closing number 6', '[U09990305]');
        Observer.Expect('999 closing number 7', '[ 5 mrt 0999]');
        Observer.Expect('999 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 closing number 9', '[0999-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang2067_nlBE_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, after CurrReport.Language := 2067 and CurrReport.FormatRegion := 'nl-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2067, 'nl-BE', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 1', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 2', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 4', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 5', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 7', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 both ways number 0', 'true 1949-05-03 03/05/1949');
        Observer.Expect('1949 both ways number 1', 'true 1949-05-03 03/05/1949');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('2024 number 0', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 1', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 2', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 3', 'true 2005-03-24 24/03/05');
        Observer.Expect('2024 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('2024 number 5', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 6', 'true 2005-03-24 24/03/05');
        Observer.Expect('2024 number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 0', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 1', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 2', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 4', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 5', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 7', 'true 2050-12-31 31/12/2050');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 U31/12/24');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 U31/12/24');
        Observer.Expect('closing 2024 number 2', 'true 2024-12-31 31/12/24');
        Observer.Expect('closing 2024 number 3', 'true 2031-12-24 U24/12/31');
        Observer.Expect('closing 2024 number 4', 'true 2024-12-31 31/12/24');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 U31/12/24');
        Observer.Expect('closing 2024 number 6', 'true 2031-12-24 U24/12/31');
        Observer.Expect('closing 2024 number 7', 'true 2024-12-31 31/12/24');
        Observer.Verify();
    end;

    [Test]
    procedure Lang2060_frBE_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, after CurrReport.Language := 2060 and CurrReport.FormatRegion := 'fr-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2060, 'fr-BE', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '05/03/1949 # Date Field: 05/03/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-05-03 1949-05-03 03/05/1949');
        Observer.Expect('2024-03-05 texts', '05/03/24 # Date Field: 05/03/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 05/03/24');
        Observer.Expect('2031-03-05 texts', '05/03/31 # Date Field: 05/03/31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 05/03/31');
        Observer.Expect('2035-03-05 texts', '05/03/35 # Date Field: 05/03/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 05/03/35');
        Observer.Expect('2038-12-13 texts', '13/12/38 # Date Field: 13/12/38 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 13/12/38');
        Observer.Expect('2039-03-05 texts', '05/03/39 # Date Field: 05/03/39 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 05/03/39');
        Observer.Expect('2049-03-05 texts', '05/03/49 # Date Field: 05/03/49 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 05/03/49');
        Observer.Expect('2050-03-05 texts', '05/03/2050 # Date Field: 05/03/2050 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-05-03 2050-05-03 03/05/2050');
        Observer.Expect('closing 2024 texts', 'C31/12/24 # Date Field: C31/12/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 C31/12/24');
        Observer.Expect('closing 2035 texts', 'C31/12/35 # Date Field: C31/12/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 C31/12/35');
        Observer.Expect('closing 1949 texts', 'C31/12/1949 # Date Field: C31/12/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 C31/12/1949');
        Observer.Expect('range texts', '05/03/24..07/04/35 # Date Field: 05/03/24..07/04/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 05/03/24..07/04/35');
        Observer.Verify();
    end;

    [Test]
    procedure Lang2060_frBE_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, after CurrReport.Language := 2060 and CurrReport.FormatRegion := 'fr-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2060, 'fr-BE', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '05/03/35 14:30 # DateTime Field: 05/03/35 14:30');
        Observer.Expect('DateTime minute read back', 'Oui 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '05/03/35 14:30:15,123 # DateTime Field: 05/03/35 14:30:15,123');
        Observer.Expect('DateTime milliseconds read back', 'Oui 2035-03-05');
        Observer.Expect('DateTime half a second texts', '05/03/24 09:05:07,5 # DateTime Field: 05/03/24 09:05:07,5');
        Observer.Expect('DateTime half a second read back', 'Oui 2024-03-05');
        Observer.Expect('DateTime last second texts', '05/03/24 23:59:59 # DateTime Field: 05/03/24 23:59:59');
        Observer.Expect('DateTime last second read back', 'Oui 2024-03-05');
        Observer.Expect('Time second texts', '09:05:07 # Time Field: 09:05:07 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', '14:30:15,123 # Time Field: 14:30:15,123 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', '09:05:07,5 # Time Field: 09:05:07,5 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure Lang2060_frBE_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, after CurrReport.Language := 2060 and CurrReport.FormatRegion := 'fr-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2060, 'fr-BE', 'Milliseconds');
        Observer.Expect('14:30:15.5', '14:30:15 # 14:30:15,5 # 143015.5T # 05/03/24 14:30 # 05/03/24 14:30:15,5 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05/03/24 14:30 # 05/03/24 14:30:15,12 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.05', '14:30:15 # 14:30:15,05 # 143015.05T # 05/03/24 14:30 # 05/03/24 14:30:15,05 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.007', '14:30:15 # 14:30:15,007 # 143015.007T # 05/03/24 14:30 # 05/03/24 14:30:15,007 # 05/03/24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05/03/24 14:30 # 05/03/24 14:30:15,12 # 05/03/24 14:30:15');
        Observer.Expect('00:00:00.001', '00:00:00 # 00:00:00,001 # 000000.001T # 05/03/24 00:00 # 05/03/24 00:00:00,001 # 05/03/24 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Lang2060_frBE_OldYears()
    // CLAIM: the format numbers 0 to 9 of a Date in the years 5, 999, 1000 and 9999 and of closing dates in 5 and 999, after CurrReport.Language := 2060 and CurrReport.FormatRegion := 'fr-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2060, 'fr-BE', 'OldYears');
        Observer.Expect('5 number 0', '[05/03/0005]');
        Observer.Expect('5 number 1', '[05/03/0005]');
        Observer.Expect('5 number 2', '[05030005D]');
        Observer.Expect('5 number 3', '[0005/03/05]');
        Observer.Expect('5 number 4', '[5 mars 0005]');
        Observer.Expect('5 number 5', '[05030005]');
        Observer.Expect('5 number 6', '[00050305]');
        Observer.Expect('5 number 7', '[ 5 mars 0005]');
        Observer.Expect('5 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 number 9', '[0005-03-05]');
        Observer.Expect('999 number 0', '[05/03/0999]');
        Observer.Expect('999 number 1', '[05/03/0999]');
        Observer.Expect('999 number 2', '[05030999D]');
        Observer.Expect('999 number 3', '[0999/03/05]');
        Observer.Expect('999 number 4', '[5 mars 0999]');
        Observer.Expect('999 number 5', '[05030999]');
        Observer.Expect('999 number 6', '[09990305]');
        Observer.Expect('999 number 7', '[ 5 mars 0999]');
        Observer.Expect('999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 number 9', '[0999-03-05]');
        Observer.Expect('1000 number 0', '[05/03/1000]');
        Observer.Expect('1000 number 1', '[05/03/1000]');
        Observer.Expect('1000 number 2', '[05031000D]');
        Observer.Expect('1000 number 3', '[1000/03/05]');
        Observer.Expect('1000 number 4', '[5 mars 1000]');
        Observer.Expect('1000 number 5', '[05031000]');
        Observer.Expect('1000 number 6', '[10000305]');
        Observer.Expect('1000 number 7', '[ 5 mars 1000]');
        Observer.Expect('1000 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1000 number 9', '[1000-03-05]');
        Observer.Expect('9999 number 0', '[05/03/9999]');
        Observer.Expect('9999 number 1', '[05/03/9999]');
        Observer.Expect('9999 number 2', '[05039999D]');
        Observer.Expect('9999 number 3', '[9999/03/05]');
        Observer.Expect('9999 number 4', '[5 mars 9999]');
        Observer.Expect('9999 number 5', '[05039999]');
        Observer.Expect('9999 number 6', '[99990305]');
        Observer.Expect('9999 number 7', '[ 5 mars 9999]');
        Observer.Expect('9999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('9999 number 9', '[9999-03-05]');
        Observer.Expect('5 closing number 0', '[C05/03/0005]');
        Observer.Expect('5 closing number 1', '[C05/03/0005]');
        Observer.Expect('5 closing number 2', '[05030005CD]');
        Observer.Expect('5 closing number 3', '[C0005/03/05]');
        Observer.Expect('5 closing number 4', '[C5 mars 0005]');
        Observer.Expect('5 closing number 5', '[C05030005]');
        Observer.Expect('5 closing number 6', '[C00050305]');
        Observer.Expect('5 closing number 7', '[ 5 mars 0005]');
        Observer.Expect('5 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 closing number 9', '[0005-03-05]');
        Observer.Expect('999 closing number 0', '[C05/03/0999]');
        Observer.Expect('999 closing number 1', '[C05/03/0999]');
        Observer.Expect('999 closing number 2', '[05030999CD]');
        Observer.Expect('999 closing number 3', '[C0999/03/05]');
        Observer.Expect('999 closing number 4', '[C5 mars 0999]');
        Observer.Expect('999 closing number 5', '[C05030999]');
        Observer.Expect('999 closing number 6', '[C09990305]');
        Observer.Expect('999 closing number 7', '[ 5 mars 0999]');
        Observer.Expect('999 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 closing number 9', '[0999-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang2060_frBE_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, after CurrReport.Language := 2060 and CurrReport.FormatRegion := 'fr-BE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 2060, 'fr-BE', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 1', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 2', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 5', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 0', 'true 1949-05-03 03/05/1949');
        Observer.Expect('1949 both ways number 1', 'true 1949-05-03 03/05/1949');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('2024 number 0', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 1', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 2', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 3', 'true 2005-03-24 24/03/05');
        Observer.Expect('2024 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('2024 number 5', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 6', 'true 2005-03-24 24/03/05');
        Observer.Expect('2024 number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 0', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 1', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 2', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 5', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 7', 'false 2020-02-02 02/02/20');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 2', 'true 2024-12-31 31/12/24');
        Observer.Expect('closing 2024 number 3', 'true 2031-12-24 C24/12/31');
        Observer.Expect('closing 2024 number 4', 'false 2020-02-02 02/02/20');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 6', 'true 2031-12-24 C24/12/31');
        Observer.Expect('closing 2024 number 7', 'false 2020-02-02 02/02/20');
        Observer.Verify();
    end;

    [Test]
    procedure Lang4108_frCH_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, after CurrReport.Language := 4108 and CurrReport.FormatRegion := 'fr-CH'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 4108, 'fr-CH', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '05.03.1949 # Date Field: 05.03.1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-05-03 1949-05-03 03.05.1949');
        Observer.Expect('2024-03-05 texts', '05.03.24 # Date Field: 05.03.24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 05.03.24');
        Observer.Expect('2031-03-05 texts', '05.03.31 # Date Field: 05.03.31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 05.03.31');
        Observer.Expect('2035-03-05 texts', '05.03.35 # Date Field: 05.03.35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 05.03.35');
        Observer.Expect('2038-12-13 texts', '13.12.38 # Date Field: 13.12.38 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 13.12.38');
        Observer.Expect('2039-03-05 texts', '05.03.39 # Date Field: 05.03.39 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 05.03.39');
        Observer.Expect('2049-03-05 texts', '05.03.49 # Date Field: 05.03.49 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 05.03.49');
        Observer.Expect('2050-03-05 texts', '05.03.2050 # Date Field: 05.03.2050 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-05-03 2050-05-03 03.05.2050');
        Observer.Expect('closing 2024 texts', 'C31.12.24 # Date Field: C31.12.24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 C31.12.24');
        Observer.Expect('closing 2035 texts', 'C31.12.35 # Date Field: C31.12.35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 C31.12.35');
        Observer.Expect('closing 1949 texts', 'C31.12.1949 # Date Field: C31.12.1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 C31.12.1949');
        Observer.Expect('range texts', '05.03.24..07.04.35 # Date Field: 05.03.24..07.04.35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 05.03.24..07.04.35');
        Observer.Verify();
    end;

    [Test]
    procedure Lang4108_frCH_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, after CurrReport.Language := 4108 and CurrReport.FormatRegion := 'fr-CH'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 4108, 'fr-CH', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '05.03.35 14:30 # DateTime Field: 05.03.35 14:30');
        Observer.Expect('DateTime minute read back', 'Oui 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '05.03.35 14:30:15,123 # DateTime Field: 05.03.35 14:30:15,123');
        Observer.Expect('DateTime milliseconds read back', 'Oui 2035-03-05');
        Observer.Expect('DateTime half a second texts', '05.03.24 09:05:07,5 # DateTime Field: 05.03.24 09:05:07,5');
        Observer.Expect('DateTime half a second read back', 'Oui 2024-03-05');
        Observer.Expect('DateTime last second texts', '05.03.24 23:59:59 # DateTime Field: 05.03.24 23:59:59');
        Observer.Expect('DateTime last second read back', 'Oui 2024-03-05');
        Observer.Expect('Time second texts', '09:05:07 # Time Field: 09:05:07 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', '14:30:15,123 # Time Field: 14:30:15,123 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', '09:05:07,5 # Time Field: 09:05:07,5 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure Lang4108_frCH_Milliseconds()
    // CLAIM: the milliseconds of a Time (numbers 0, 1, 2) and of a DateTime (numbers 0, 1, 3) lose their trailing zeros in number 1, after CurrReport.Language := 4108 and CurrReport.FormatRegion := 'fr-CH'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 4108, 'fr-CH', 'Milliseconds');
        Observer.Expect('14:30:15.5', '14:30:15 # 14:30:15,5 # 143015.5T # 05.03.24 14:30 # 05.03.24 14:30:15,5 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05.03.24 14:30 # 05.03.24 14:30:15,12 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.05', '14:30:15 # 14:30:15,05 # 143015.05T # 05.03.24 14:30 # 05.03.24 14:30:15,05 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.007', '14:30:15 # 14:30:15,007 # 143015.007T # 05.03.24 14:30 # 05.03.24 14:30:15,007 # 05.03.24 14:30:15');
        Observer.Expect('14:30:15.12', '14:30:15 # 14:30:15,12 # 143015.12T # 05.03.24 14:30 # 05.03.24 14:30:15,12 # 05.03.24 14:30:15');
        Observer.Expect('00:00:00.001', '00:00:00 # 00:00:00,001 # 000000.001T # 05.03.24 00:00 # 05.03.24 00:00:00,001 # 05.03.24 00:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure Lang4108_frCH_OldYears()
    // CLAIM: the format numbers 0 to 9 of a Date in the years 5, 999, 1000 and 9999 and of closing dates in 5 and 999, after CurrReport.Language := 4108 and CurrReport.FormatRegion := 'fr-CH'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 4108, 'fr-CH', 'OldYears');
        Observer.Expect('5 number 0', '[05.03.0005]');
        Observer.Expect('5 number 1', '[05.03.0005]');
        Observer.Expect('5 number 2', '[05030005D]');
        Observer.Expect('5 number 3', '[0005.03.05]');
        Observer.Expect('5 number 4', '[5 mars 0005]');
        Observer.Expect('5 number 5', '[05030005]');
        Observer.Expect('5 number 6', '[00050305]');
        Observer.Expect('5 number 7', '[ 5 mars 0005]');
        Observer.Expect('5 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 number 9', '[0005-03-05]');
        Observer.Expect('999 number 0', '[05.03.0999]');
        Observer.Expect('999 number 1', '[05.03.0999]');
        Observer.Expect('999 number 2', '[05030999D]');
        Observer.Expect('999 number 3', '[0999.03.05]');
        Observer.Expect('999 number 4', '[5 mars 0999]');
        Observer.Expect('999 number 5', '[05030999]');
        Observer.Expect('999 number 6', '[09990305]');
        Observer.Expect('999 number 7', '[ 5 mars 0999]');
        Observer.Expect('999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 number 9', '[0999-03-05]');
        Observer.Expect('1000 number 0', '[05.03.1000]');
        Observer.Expect('1000 number 1', '[05.03.1000]');
        Observer.Expect('1000 number 2', '[05031000D]');
        Observer.Expect('1000 number 3', '[1000.03.05]');
        Observer.Expect('1000 number 4', '[5 mars 1000]');
        Observer.Expect('1000 number 5', '[05031000]');
        Observer.Expect('1000 number 6', '[10000305]');
        Observer.Expect('1000 number 7', '[ 5 mars 1000]');
        Observer.Expect('1000 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('1000 number 9', '[1000-03-05]');
        Observer.Expect('9999 number 0', '[05.03.9999]');
        Observer.Expect('9999 number 1', '[05.03.9999]');
        Observer.Expect('9999 number 2', '[05039999D]');
        Observer.Expect('9999 number 3', '[9999.03.05]');
        Observer.Expect('9999 number 4', '[5 mars 9999]');
        Observer.Expect('9999 number 5', '[05039999]');
        Observer.Expect('9999 number 6', '[99990305]');
        Observer.Expect('9999 number 7', '[ 5 mars 9999]');
        Observer.Expect('9999 number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('9999 number 9', '[9999-03-05]');
        Observer.Expect('5 closing number 0', '[C05.03.0005]');
        Observer.Expect('5 closing number 1', '[C05.03.0005]');
        Observer.Expect('5 closing number 2', '[05030005CD]');
        Observer.Expect('5 closing number 3', '[C0005.03.05]');
        Observer.Expect('5 closing number 4', '[C5 mars 0005]');
        Observer.Expect('5 closing number 5', '[C05030005]');
        Observer.Expect('5 closing number 6', '[C00050305]');
        Observer.Expect('5 closing number 7', '[ 5 mars 0005]');
        Observer.Expect('5 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('5 closing number 9', '[0005-03-05]');
        Observer.Expect('999 closing number 0', '[C05.03.0999]');
        Observer.Expect('999 closing number 1', '[C05.03.0999]');
        Observer.Expect('999 closing number 2', '[05030999CD]');
        Observer.Expect('999 closing number 3', '[C0999.03.05]');
        Observer.Expect('999 closing number 4', '[C5 mars 0999]');
        Observer.Expect('999 closing number 5', '[C05030999]');
        Observer.Expect('999 closing number 6', '[C09990305]');
        Observer.Expect('999 closing number 7', '[ 5 mars 0999]');
        Observer.Expect('999 closing number 8', 'error InvalidStandardFormat Standard format number 8 does not exist for the type ''Date''.');
        Observer.Expect('999 closing number 9', '[0999-03-05]');
        Observer.Verify();
    end;

    [Test]
    procedure Lang4108_frCH_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, after CurrReport.Language := 4108 and CurrReport.FormatRegion := 'fr-CH'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 4108, 'fr-CH', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 1', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 2', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 3', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 number 4', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 number 5', 'true 1949-12-31 31.12.1949');
        Observer.Expect('1949 number 6', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 number 7', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 both ways number 0', 'true 1949-05-03 03.05.1949');
        Observer.Expect('1949 both ways number 1', 'true 1949-05-03 03.05.1949');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 05.03.1949');
        Observer.Expect('1949 both ways number 3', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 both ways number 4', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 05.03.1949');
        Observer.Expect('1949 both ways number 6', 'false 2020-02-02 02.02.20');
        Observer.Expect('1949 both ways number 7', 'false 2020-02-02 02.02.20');
        Observer.Expect('2024 number 0', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 1', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 2', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 3', 'true 2005-03-24 24.03.05');
        Observer.Expect('2024 number 4', 'false 2020-02-02 02.02.20');
        Observer.Expect('2024 number 5', 'true 2024-03-05 05.03.24');
        Observer.Expect('2024 number 6', 'true 2005-03-24 24.03.05');
        Observer.Expect('2024 number 7', 'false 2020-02-02 02.02.20');
        Observer.Expect('2050 number 0', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 1', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 2', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 3', 'false 2020-02-02 02.02.20');
        Observer.Expect('2050 number 4', 'false 2020-02-02 02.02.20');
        Observer.Expect('2050 number 5', 'true 2050-12-31 31.12.2050');
        Observer.Expect('2050 number 6', 'false 2020-02-02 02.02.20');
        Observer.Expect('2050 number 7', 'false 2020-02-02 02.02.20');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 C31.12.24');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 C31.12.24');
        Observer.Expect('closing 2024 number 2', 'true 2024-12-31 31.12.24');
        Observer.Expect('closing 2024 number 3', 'true 2031-12-24 C24.12.31');
        Observer.Expect('closing 2024 number 4', 'false 2020-02-02 02.02.20');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 C31.12.24');
        Observer.Expect('closing 2024 number 6', 'true 2031-12-24 C24.12.31');
        Observer.Expect('closing 2024 number 7', 'false 2020-02-02 02.02.20');
        Observer.Verify();
    end;

    [Test]
    procedure PropertyGb_DateFilters()
    // CLAIM: GetFilter, GetFilters and GetView of a Date filter, closing dates and a range included, and what SetFilter reads from the GetFilter text, in a report with FormatRegion = 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Gb", 0, '', 'DateFilters');
        Observer.Expect('1949-03-05 texts', '05/03/1949 # Date Field: 05/03/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(1949-03-05))');
        Observer.Expect('1949-03-05 read back', '1949-05-03 1949-05-03 03/05/1949');
        Observer.Expect('2024-03-05 texts', '05/03/24 # Date Field: 05/03/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('2024-03-05 read back', '2024-03-05 2024-03-05 05/03/24');
        Observer.Expect('2031-03-05 texts', '05/03/31 # Date Field: 05/03/31 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2031-03-05))');
        Observer.Expect('2031-03-05 read back', '2031-03-05 2031-03-05 05/03/31');
        Observer.Expect('2035-03-05 texts', '05/03/35 # Date Field: 05/03/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2035-03-05))');
        Observer.Expect('2035-03-05 read back', '2035-03-05 2035-03-05 05/03/35');
        Observer.Expect('2038-12-13 texts', '13/12/38 # Date Field: 13/12/38 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2038-12-13))');
        Observer.Expect('2038-12-13 read back', '2038-12-13 2038-12-13 13/12/38');
        Observer.Expect('2039-03-05 texts', '05/03/39 # Date Field: 05/03/39 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2039-03-05))');
        Observer.Expect('2039-03-05 read back', '2039-03-05 2039-03-05 05/03/39');
        Observer.Expect('2049-03-05 texts', '05/03/49 # Date Field: 05/03/49 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2049-03-05))');
        Observer.Expect('2049-03-05 read back', '2049-03-05 2049-03-05 05/03/49');
        Observer.Expect('2050-03-05 texts', '05/03/2050 # Date Field: 05/03/2050 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2050-03-05))');
        Observer.Expect('2050-03-05 read back', '2050-05-03 2050-05-03 03/05/2050');
        Observer.Expect('closing 2024 texts', 'C31/12/24 # Date Field: C31/12/24 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing 2024 read back', '2024-12-31 2024-12-31 C31/12/24');
        Observer.Expect('closing 2035 texts', 'C31/12/35 # Date Field: C31/12/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2035-12-31))');
        Observer.Expect('closing 2035 read back', '2035-12-31 2035-12-31 C31/12/35');
        Observer.Expect('closing 1949 texts', 'C31/12/1949 # Date Field: C31/12/1949 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-12-31))');
        Observer.Expect('closing 1949 read back', '1949-12-31 1949-12-31 C31/12/1949');
        Observer.Expect('range texts', '05/03/24..07/04/35 # Date Field: 05/03/24..07/04/35 # VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05..2035-04-07))');
        Observer.Expect('range read back', '2024-03-05 2035-04-07 05/03/24..07/04/35');
        Observer.Verify();
    end;

    [Test]
    procedure PropertyGb_TimeFilters()
    // CLAIM: GetFilter and GetFilters of a DateTime filter and GetFilter, GetFilters and GetView of a Time filter, and what SetFilter reads from the GetFilter text, in a report with FormatRegion = 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Gb", 0, '', 'TimeFilters');
        Observer.Expect('DateTime minute texts', '05/03/35 14:30 # DateTime Field: 05/03/35 14:30');
        Observer.Expect('DateTime minute read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime milliseconds texts', '05/03/35 14:30:15.123 # DateTime Field: 05/03/35 14:30:15.123');
        Observer.Expect('DateTime milliseconds read back', 'Yes 2035-03-05');
        Observer.Expect('DateTime half a second texts', '05/03/24 09:05:07.5 # DateTime Field: 05/03/24 09:05:07.5');
        Observer.Expect('DateTime half a second read back', 'Yes 2024-03-05');
        Observer.Expect('DateTime last second texts', '05/03/24 23:59:59 # DateTime Field: 05/03/24 23:59:59');
        Observer.Expect('DateTime last second read back', 'Yes 2024-03-05');
        Observer.Expect('Time second texts', '09:05:07 # Time Field: 09:05:07 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07))');
        Observer.Expect('Time second read back', '09:05:07 09:05:07');
        Observer.Expect('Time milliseconds texts', '14:30:15.123 # Time Field: 14:30:15.123 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('Time milliseconds read back', '14:30:15.123 14:30:15.123');
        Observer.Expect('Time half a second texts', '09:05:07.5 # Time Field: 09:05:07.5 # VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(09:05:07.5))');
        Observer.Expect('Time half a second read back', '09:05:07.5 09:05:07.5');
        Observer.Verify();
    end;

    [Test]
    procedure PropertyGb_Evaluates()
    // CLAIM: Evaluate of the texts that Format writes with the numbers 0 to 7, in a report with FormatRegion = 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Gb", 0, '', 'Evaluates');
        Observer.Expect('1949 number 0', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 1', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 2', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 4', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 5', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 number 7', 'true 1949-12-31 31/12/1949');
        Observer.Expect('1949 both ways number 0', 'true 1949-05-03 03/05/1949');
        Observer.Expect('1949 both ways number 1', 'true 1949-05-03 03/05/1949');
        Observer.Expect('1949 both ways number 2', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 4', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 5', 'true 1949-03-05 05/03/1949');
        Observer.Expect('1949 both ways number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('1949 both ways number 7', 'true 1949-03-05 05/03/1949');
        Observer.Expect('2024 number 0', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 1', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 2', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 3', 'true 2005-03-24 24/03/05');
        Observer.Expect('2024 number 4', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 5', 'true 2024-03-05 05/03/24');
        Observer.Expect('2024 number 6', 'true 2005-03-24 24/03/05');
        Observer.Expect('2024 number 7', 'true 2024-03-05 05/03/24');
        Observer.Expect('2050 number 0', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 1', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 2', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 3', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 4', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 5', 'true 2050-12-31 31/12/2050');
        Observer.Expect('2050 number 6', 'false 2020-02-02 02/02/20');
        Observer.Expect('2050 number 7', 'true 2050-12-31 31/12/2050');
        Observer.Expect('closing 2024 number 0', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 1', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 2', 'true 2024-12-31 31/12/24');
        Observer.Expect('closing 2024 number 3', 'true 2031-12-24 C24/12/31');
        Observer.Expect('closing 2024 number 4', 'true 2024-12-31 31/12/24');
        Observer.Expect('closing 2024 number 5', 'true 2024-12-31 C31/12/24');
        Observer.Expect('closing 2024 number 6', 'true 2031-12-24 C24/12/31');
        Observer.Expect('closing 2024 number 7', 'true 2024-12-31 31/12/24');
        Observer.Verify();
    end;

    [Test]
    procedure NoReport_Views()
    // CLAIM: GetView of a Date, closing dates, a Time and a DateTime, and what SetView reads from that view, in no report.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start(0, '', '');
        Log.Views();
        Log.ObserveAll(Observer);
        Observer.Expect('date view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('date same view', 'true');
        Observer.Expect('date filter read back', 'Date Field: 03/05/24');
        Observer.Expect('closing date view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing date same view', 'true');
        Observer.Expect('closing date filter read back', 'Date Field: C12/31/24');
        Observer.Expect('closing date 1949 view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-03-05))');
        Observer.Expect('closing date 1949 same view', 'true');
        Observer.Expect('closing date 1949 filter read back', 'Date Field: C03/05/1949');
        Observer.Expect('range to a closing date view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-01-01..C2024-12-31))');
        Observer.Expect('range to a closing date same view', 'true');
        Observer.Expect('range to a closing date filter read back', 'Date Field: 01/01/24..C12/31/24');
        Observer.Expect('comparison with closing dates view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(>C2023-12-31&<>C2024-12-31))');
        Observer.Expect('comparison with closing dates same view', 'true');
        Observer.Expect('comparison with closing dates filter read back', 'Date Field: >C12/31/23&<>C12/31/24');
        Observer.Expect('time view', 'VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('time same view', 'true');
        Observer.Expect('time filter read back', 'Time Field:  2:30:15.123 PM');
        Observer.Expect('datetime same view', 'true');
        Observer.Expect('datetime filter read back', 'DateTime Field: 03/05/24 02:30:15.123 PM');
        Observer.Verify();
    end;

    [Test]
    procedure NoRegion_Views()
    // CLAIM: GetView of a Date, closing dates, a Time and a DateTime, and what SetView reads from that view, in a report without a region.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, '', 'Views');
        Observer.Expect('date view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('date same view', 'true');
        Observer.Expect('date filter read back', 'Date Field: 03/05/24');
        Observer.Expect('closing date view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing date same view', 'true');
        Observer.Expect('closing date filter read back', 'Date Field: C12/31/24');
        Observer.Expect('closing date 1949 view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-03-05))');
        Observer.Expect('closing date 1949 same view', 'true');
        Observer.Expect('closing date 1949 filter read back', 'Date Field: C03/05/1949');
        Observer.Expect('range to a closing date view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-01-01..C2024-12-31))');
        Observer.Expect('range to a closing date same view', 'true');
        Observer.Expect('range to a closing date filter read back', 'Date Field: 01/01/24..C12/31/24');
        Observer.Expect('comparison with closing dates view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(>C2023-12-31&<>C2024-12-31))');
        Observer.Expect('comparison with closing dates same view', 'true');
        Observer.Expect('comparison with closing dates filter read back', 'Date Field: >C12/31/23&<>C12/31/24');
        Observer.Expect('time view', 'VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('time same view', 'true');
        Observer.Expect('time filter read back', 'Time Field:  2:30:15.123 PM');
        Observer.Expect('datetime same view', 'true');
        Observer.Expect('datetime filter read back', 'DateTime Field: 03/05/24 02:30:15.123 PM');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_enGB_Views()
    // CLAIM: GetView of a Date, closing dates, a Time and a DateTime, and what SetView reads from that view, after CurrReport.FormatRegion := 'en-GB'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'en-GB', 'Views');
        Observer.Expect('date view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('date same view', 'true');
        Observer.Expect('date filter read back', 'Date Field: 05/03/24');
        Observer.Expect('closing date view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing date same view', 'true');
        Observer.Expect('closing date filter read back', 'Date Field: C31/12/24');
        Observer.Expect('closing date 1949 view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-03-05))');
        Observer.Expect('closing date 1949 same view', 'true');
        Observer.Expect('closing date 1949 filter read back', 'Date Field: C05/03/1949');
        Observer.Expect('range to a closing date view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-01-01..C2024-12-31))');
        Observer.Expect('range to a closing date same view', 'true');
        Observer.Expect('range to a closing date filter read back', 'Date Field: 01/01/24..C31/12/24');
        Observer.Expect('comparison with closing dates view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(>C2023-12-31&<>C2024-12-31))');
        Observer.Expect('comparison with closing dates same view', 'true');
        Observer.Expect('comparison with closing dates filter read back', 'Date Field: >C31/12/23&<>C31/12/24');
        Observer.Expect('time view', 'VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('time same view', 'true');
        Observer.Expect('time filter read back', 'Time Field: 14:30:15.123');
        Observer.Expect('datetime same view', 'true');
        Observer.Expect('datetime filter read back', 'DateTime Field: 05/03/24 14:30:15.123');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_deDE_Views()
    // CLAIM: GetView of a Date, closing dates, a Time and a DateTime, and what SetView reads from that view, after CurrReport.FormatRegion := 'de-DE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'de-DE', 'Views');
        Observer.Expect('date view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('date same view', 'true');
        Observer.Expect('date filter read back', 'Date Field: 05.03.24');
        Observer.Expect('closing date view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing date same view', 'true');
        Observer.Expect('closing date filter read back', 'Date Field: C31.12.24');
        Observer.Expect('closing date 1949 view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-03-05))');
        Observer.Expect('closing date 1949 same view', 'true');
        Observer.Expect('closing date 1949 filter read back', 'Date Field: C05.03.1949');
        Observer.Expect('range to a closing date view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-01-01..C2024-12-31))');
        Observer.Expect('range to a closing date same view', 'true');
        Observer.Expect('range to a closing date filter read back', 'Date Field: 01.01.24..C31.12.24');
        Observer.Expect('comparison with closing dates view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(>C2023-12-31&<>C2024-12-31))');
        Observer.Expect('comparison with closing dates same view', 'true');
        Observer.Expect('comparison with closing dates filter read back', 'Date Field: >C31.12.23&<>C31.12.24');
        Observer.Expect('time view', 'VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('time same view', 'true');
        Observer.Expect('time filter read back', 'Time Field: 14:30:15,123');
        Observer.Expect('datetime same view', 'true');
        Observer.Expect('datetime filter read back', 'DateTime Field: 05.03.24 14:30:15,123');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_svSE_Views()
    // CLAIM: GetView of a Date, closing dates, a Time and a DateTime, and what SetView reads from that view, after CurrReport.FormatRegion := 'sv-SE'.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observe(Observer, Report::"RPT Region Dates Setter", 0, 'sv-SE', 'Views');
        Observer.Expect('date view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-03-05))');
        Observer.Expect('date same view', 'true');
        Observer.Expect('date filter read back', 'Date Field: 24-03-05');
        Observer.Expect('closing date view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C2024-12-31))');
        Observer.Expect('closing date same view', 'true');
        Observer.Expect('closing date filter read back', 'Date Field: C24-12-31');
        Observer.Expect('closing date 1949 view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(C1949-03-05))');
        Observer.Expect('closing date 1949 same view', 'true');
        Observer.Expect('closing date 1949 filter read back', 'Date Field: C1949-03-05');
        Observer.Expect('range to a closing date view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(2024-01-01..C2024-12-31))');
        Observer.Expect('range to a closing date same view', 'true');
        Observer.Expect('range to a closing date filter read back', 'Date Field: 24-01-01..C24-12-31');
        Observer.Expect('comparison with closing dates view', 'VERSION(1) SORTING(Entry No.) WHERE(Date Field=FILTER(>C2023-12-31&<>C2024-12-31))');
        Observer.Expect('comparison with closing dates same view', 'true');
        Observer.Expect('comparison with closing dates filter read back', 'Date Field: >C23-12-31&<>C24-12-31');
        Observer.Expect('time view', 'VERSION(1) SORTING(Entry No.) WHERE(Time Field=FILTER(14:30:15.123))');
        Observer.Expect('time same view', 'true');
        Observer.Expect('time filter read back', 'Time Field: 14:30:15,123');
        Observer.Expect('datetime same view', 'true');
        Observer.Expect('datetime filter read back', 'DateTime Field: 24-03-05 14:30:15,123');
        Observer.Verify();
    end;
}
