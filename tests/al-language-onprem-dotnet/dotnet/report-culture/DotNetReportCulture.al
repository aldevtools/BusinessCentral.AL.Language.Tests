// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-formatregion-property
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app
// local object: the FormatRegion property, the triggers and the start of the reports 99430-99433 and 99436 and of report extension 99437 are under test
// Probe: which .NET culture code in a report runs in (CultureInfo.CurrentCulture), beside the cells of AmPm_ReportFormatRegion in
// codeunit 99043 (FormatRegion = 'de-DE' and none, OnPreReport and OnAfterGetRecord, Report.Run).
// Area, one cell per line:
//   - every report trigger, with the property and without, and after the report;
//   - CurrReport.FormatRegion := in each trigger that has a next one, in a procedure, twice in a trigger, and for 15 regions (texts and
//     the settings they come from);
//   - CurrReport.Language := and GlobalLanguage := in the trigger;
//   - the start: Report.Run, RunModal, Execute, a report variable, SaveAs Xml (static, variable, variable with FormatRegion);
//   - the source expression of a column, and the triggers of a report extension;
//   - a report started from a trigger of another report;
//   - a culture AL code sets itself (CultureInfo.CurrentCulture :=): in the test, and in a procedure that OnPreReport calls.
// Measured on BC on Linux 29.0; the three versions of the CI run the same cells.
//   - The culture is the region of the property, else en-US, in every trigger of the report and of a report extension and in the
//     source expressions of columns. OnInitReport keeps the culture of the caller.
//   - After the report the caller's culture is back. The start of the report makes no difference; a SaveAs of a variable with
//     FormatRegion uses that region.
//   - A new culture, set by CurrReport.FormatRegion := or by AL code, ends with the procedure or trigger that set it. AL's Format
//     brings a region that was set before back: DotNetReportCultureConversions.al.
//   - CurrReport.Language := and GlobalLanguage do not change it; the UI culture follows GlobalLanguage.
//   - A report without the property, started from a trigger, runs in the culture of that trigger, OnInitReport included.
// Measured on Linux only, because no BC on Windows was at hand: the texts and settings of the regions come from the culture data of
// the server. So ReportCulture_Regions and ReportCulture_RegionSettings assert the name of each of the 15 cultures, and the texts
// only for en-US and for de-DE and en-GB, the two regions whose short date and times codeunit 99043 asserts too. The texts of the other regions
// stand there as comments. Possible Linux suspect: the texts of de-DE and en-GB, the long date most of all.
// Not covered here: request pages and changed formats (DotNetReportCultureFormats.al), OnPreRendering, extensions of another app, SaveAs in other formats.
// BC versions: 27, 28, 29

dotnet
{
    assembly("mscorlib")
    {
        type("System.DateTime"; LtRcDateTime) { }
        type("System.Double"; LtRcDouble) { }
        type("System.Globalization.CultureInfo"; LtRcCulture) { }
        type("System.Globalization.DateTimeFormatInfo"; LtRcDateFormat) { }
        type("System.Globalization.NumberFormatInfo"; LtRcNumberFormat) { }
    }
}

codeunit 99434 "DOT ReportCulture Text"
{
    SingleInstance = true;

    var
        Lines: Text;
        Mode: Text;
        Region: Text;

    procedure Start(NewMode: Text; NewRegion: Text)
    begin
        Lines := '';
        Mode := NewMode;
        Region := NewRegion;
    end;

    procedure Is(What: Text): Boolean
    begin
        exit(Mode = What);
    end;

    procedure WantedRegion(): Text
    begin
        exit(Region);
    end;

    procedure Add(Place: Text)
    begin
        if Lines <> '' then
            Lines += ' | ';
        Lines += Place + ': ' + Here();
    end;

    // For the source expression of a column: logs the culture and gives a number.
    procedure Column(): Integer
    begin
        Add('column');
        exit(1);
    end;

    procedure Take(): Text
    begin
        exit(Lines);
    end;

    // The current culture, a number and a short date in it, and the UI culture.
    procedure Here(): Text
    var
        Culture: DotNet LtRcCulture;
        Dn: DotNet LtRcDateTime;
        Number: DotNet LtRcDouble;
    begin
        Dn := Dn.DateTime(2023, 1, 15, 15, 4, 5);
        Number := Number.Parse('1234.5', Culture.InvariantCulture);
        exit(Culture.CurrentCulture.Name + ' ' + Number.ToString() + ' ' + Dn.ToString('d') + ' ui=' + Culture.CurrentUICulture.Name);
    end;

    // More of the culture: a number with group separators, a date with time, a short time and a long date, spelled with <U+XXXX> outside ASCII.
    procedure Patterns(): Text
    var
        Culture: DotNet LtRcCulture;
        Dn: DotNet LtRcDateTime;
        Number: DotNet LtRcDouble;
    begin
        Dn := Dn.DateTime(2023, 1, 15, 15, 4, 5);
        Number := Number.Parse('-1234567.5', Culture.InvariantCulture);
        exit(Culture.CurrentCulture.Name + ' [' + Spell(Number.ToString('N1')) + '] [' + Spell(Dn.ToString()) + '] [' + Spell(Dn.ToString('t')) + '] [' + Spell(Dn.ToString('D')) + ']');
    end;

    // The settings those texts come from.
    procedure Settings(): Text
    var
        Culture: DotNet LtRcCulture;
        Dates: DotNet LtRcDateFormat;
        Numbers: DotNet LtRcNumberFormat;
    begin
        Dates := Culture.CurrentCulture.DateTimeFormat;
        Numbers := Culture.CurrentCulture.NumberFormat;
        exit(Culture.CurrentCulture.Name + ' [' + Spell(Dates.ShortDatePattern) + '] [' + Spell(Dates.LongDatePattern) + '] [' + Spell(Dates.ShortTimePattern) + '] [' + Spell(Dates.LongTimePattern) + '] [' + Spell(Dates.MonthDayPattern) + '] [' + Spell(Dates.YearMonthPattern) + '] [' + Spell(Numbers.NumberDecimalSeparator) + '] [' + Spell(Numbers.NumberGroupSeparator) + '] [' + Spell(Numbers.CurrencyGroupSeparator) + '] [' + Spell(Numbers.PercentGroupSeparator) + '] [' + Spell(Numbers.NegativeSign) + '] [' + Spell(Numbers.CurrencySymbol) + ']');
    end;

    procedure SetCulture(Name: Text)
    var
        Culture: DotNet LtRcCulture;
        New: DotNet LtRcCulture;
    begin
        New := Culture.GetCultureInfo(Name);
        Culture.CurrentCulture := New;
        Add('in procedure');
    end;

    local procedure Spell(S: Text): Text
    var
        i: Integer;
        Code: Integer;
        Result: Text;
    begin
        for i := 1 to StrLen(S) do begin
            Code := S[i];
            if Code > 126 then
                Result += '<U+' + Hex4(Code) + '>'
            else
                Result += CopyStr(S, i, 1);
        end;
        exit(Result);
    end;

    local procedure Hex4(Code: Integer): Text
    var
        Hex: Text;
    begin
        Hex := '0123456789ABCDEF';
        exit(CopyStr(Hex, (Code div 4096) + 1, 1) + CopyStr(Hex, ((Code div 256) mod 16) + 1, 1) + CopyStr(Hex, ((Code div 16) mod 16) + 1, 1) + CopyStr(Hex, (Code mod 16) + 1, 1));
    end;
}

report 99430 "DOT ReportCulture De"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    FormatRegion = 'de-DE';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            trigger OnPreDataItem()
            begin
                T.Add('OnPreDataItem');
                if T.Is('set OnPreDataItem') then begin
                    CurrReport.FormatRegion := 'en-GB';
                    T.Add('set in OnPreDataItem');
                end;
            end;

            trigger OnAfterGetRecord()
            begin
                T.Add('OnAfterGetRecord');
                if Number = 1 then
                    if T.Is('set OnAfterGetRecord') then begin
                        CurrReport.FormatRegion := 'en-GB';
                        T.Add('set in OnAfterGetRecord');
                    end;
            end;

            trigger OnPostDataItem()
            begin
                T.Add('OnPostDataItem');
                if T.Is('set OnPostDataItem') then begin
                    CurrReport.FormatRegion := 'en-GB';
                    T.Add('set in OnPostDataItem');
                end;
            end;
        }
    }

    trigger OnInitReport()
    begin
        T.Add('OnInitReport');
    end;

    trigger OnPreReport()
    begin
        T.Add('OnPreReport');
        if T.Is('set OnPreReport') then begin
            CurrReport.FormatRegion := 'en-GB';
            T.Add('set in OnPreReport');
        end;
        case true of
            T.Is('region'), T.Is('region settings'):
                begin
                    CurrReport.FormatRegion := T.WantedRegion();
                    if T.Is('region settings') then
                        Error('%1', T.Settings());
                    Error('%1', T.Patterns());
                end;
            T.Is('procedure'):
                begin
                    SetInProcedure();
                    T.Add('after the procedure');
                end;
            T.Is('twice'):
                begin
                    CurrReport.FormatRegion := 'en-GB';
                    T.Add('en-GB');
                    CurrReport.FormatRegion := 'fr-FR';
                    T.Add('fr-FR');
                    CurrReport.FormatRegion := 'en-US';
                    T.Add('en-US');
                end;
            T.Is('language'):
                begin
                    CurrReport.Language := 2057;
                    T.Add('Language 2057');
                    CurrReport.FormatRegion := 'en-GB';
                    T.Add('en-GB after it');
                end;
            T.Is('culture in procedure'):
                begin
                    T.SetCulture('ja-JP');
                    T.Add('after the procedure');
                end;
            T.Is('nested'):
                begin
                    Report.Run(Report::"DOT ReportCulture Inner", false);
                    T.Add('after the inner report');
                end;
            T.Is('nested after setter'):
                begin
                    CurrReport.FormatRegion := 'en-GB';
                    Report.Run(Report::"DOT ReportCulture Inner", false);
                    T.Add('after the inner report');
                end;
        end;
    end;

    trigger OnPostReport()
    begin
        T.Add('OnPostReport');
    end;

    local procedure SetInProcedure()
    begin
        CurrReport.FormatRegion := 'en-GB';
        T.Add('in the procedure');
    end;

    var
        T: Codeunit "DOT ReportCulture Text";
}

report 99431 "DOT ReportCulture None"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            trigger OnPreDataItem()
            begin
                T.Add('OnPreDataItem');
                if T.Is('set OnPreDataItem') then begin
                    CurrReport.FormatRegion := 'en-GB';
                    T.Add('set in OnPreDataItem');
                end;
            end;

            trigger OnAfterGetRecord()
            begin
                T.Add('OnAfterGetRecord');
                if Number = 1 then
                    if T.Is('set OnAfterGetRecord') then begin
                        CurrReport.FormatRegion := 'en-GB';
                        T.Add('set in OnAfterGetRecord');
                    end;
            end;

            trigger OnPostDataItem()
            begin
                T.Add('OnPostDataItem');
                if T.Is('set OnPostDataItem') then begin
                    CurrReport.FormatRegion := 'en-GB';
                    T.Add('set in OnPostDataItem');
                end;
            end;
        }
    }

    trigger OnInitReport()
    begin
        T.Add('OnInitReport');
    end;

    trigger OnPreReport()
    begin
        T.Add('OnPreReport');
        if T.Is('set OnPreReport') then begin
            CurrReport.FormatRegion := 'en-GB';
            T.Add('set in OnPreReport');
        end;
        case true of
            T.Is('region'), T.Is('region settings'):
                begin
                    CurrReport.FormatRegion := T.WantedRegion();
                    if T.Is('region settings') then
                        Error('%1', T.Settings());
                    Error('%1', T.Patterns());
                end;
            T.Is('procedure'):
                begin
                    SetInProcedure();
                    T.Add('after the procedure');
                end;
            T.Is('twice'):
                begin
                    CurrReport.FormatRegion := 'en-GB';
                    T.Add('en-GB');
                    CurrReport.FormatRegion := 'fr-FR';
                    T.Add('fr-FR');
                    CurrReport.FormatRegion := 'en-US';
                    T.Add('en-US');
                end;
            T.Is('language'):
                begin
                    CurrReport.Language := 2057;
                    T.Add('Language 2057');
                    CurrReport.FormatRegion := 'en-GB';
                    T.Add('en-GB after it');
                end;
            T.Is('culture in procedure'):
                begin
                    T.SetCulture('ja-JP');
                    T.Add('after the procedure');
                end;
            T.Is('nested'):
                begin
                    Report.Run(Report::"DOT ReportCulture Inner", false);
                    T.Add('after the inner report');
                end;
            T.Is('nested after setter'):
                begin
                    CurrReport.FormatRegion := 'en-GB';
                    Report.Run(Report::"DOT ReportCulture Inner", false);
                    T.Add('after the inner report');
                end;
        end;
    end;

    trigger OnPostReport()
    begin
        T.Add('OnPostReport');
    end;

    local procedure SetInProcedure()
    begin
        CurrReport.FormatRegion := 'en-GB';
        T.Add('in the procedure');
    end;

    var
        T: Codeunit "DOT ReportCulture Text";
}

report 99432 "DOT ReportCulture Sheet"
{
    UseRequestPage = false;
    FormatRegion = 'de-DE';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            column(Culture; T.Column()) { }

            trigger OnPreDataItem()
            begin
                T.Add('OnPreDataItem');
                if T.Is('set OnPreDataItem') then begin
                    CurrReport.FormatRegion := 'en-GB';
                    T.Add('set in OnPreDataItem');
                end;
            end;

            trigger OnAfterGetRecord()
            begin
                T.Add('OnAfterGetRecord');
                if Number = 1 then
                    if T.Is('set OnAfterGetRecord') then begin
                        CurrReport.FormatRegion := 'en-GB';
                        T.Add('set in OnAfterGetRecord');
                    end;
            end;

            trigger OnPostDataItem()
            begin
                T.Add('OnPostDataItem');
                if T.Is('set OnPostDataItem') then begin
                    CurrReport.FormatRegion := 'en-GB';
                    T.Add('set in OnPostDataItem');
                end;
            end;
        }
    }

    trigger OnInitReport()
    begin
        T.Add('OnInitReport');
    end;

    trigger OnPreReport()
    begin
        T.Add('OnPreReport');
        if T.Is('set OnPreReport') then begin
            CurrReport.FormatRegion := 'en-GB';
            T.Add('set in OnPreReport');
        end;
        case true of
            T.Is('region'), T.Is('region settings'):
                begin
                    CurrReport.FormatRegion := T.WantedRegion();
                    if T.Is('region settings') then
                        Error('%1', T.Settings());
                    Error('%1', T.Patterns());
                end;
            T.Is('procedure'):
                begin
                    SetInProcedure();
                    T.Add('after the procedure');
                end;
            T.Is('twice'):
                begin
                    CurrReport.FormatRegion := 'en-GB';
                    T.Add('en-GB');
                    CurrReport.FormatRegion := 'fr-FR';
                    T.Add('fr-FR');
                    CurrReport.FormatRegion := 'en-US';
                    T.Add('en-US');
                end;
            T.Is('language'):
                begin
                    CurrReport.Language := 2057;
                    T.Add('Language 2057');
                    CurrReport.FormatRegion := 'en-GB';
                    T.Add('en-GB after it');
                end;
            T.Is('culture in procedure'):
                begin
                    T.SetCulture('ja-JP');
                    T.Add('after the procedure');
                end;
            T.Is('nested'):
                begin
                    Report.Run(Report::"DOT ReportCulture Inner", false);
                    T.Add('after the inner report');
                end;
            T.Is('nested after setter'):
                begin
                    CurrReport.FormatRegion := 'en-GB';
                    Report.Run(Report::"DOT ReportCulture Inner", false);
                    T.Add('after the inner report');
                end;
        end;
    end;

    trigger OnPostReport()
    begin
        T.Add('OnPostReport');
    end;

    local procedure SetInProcedure()
    begin
        CurrReport.FormatRegion := 'en-GB';
        T.Add('in the procedure');
    end;

    var
        T: Codeunit "DOT ReportCulture Text";
}

report 99436 "DOT ReportCulture Plain"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            column(Culture; T.Column()) { }

            trigger OnPreDataItem()
            begin
                T.Add('OnPreDataItem');
                if T.Is('set OnPreDataItem') then begin
                    CurrReport.FormatRegion := 'en-GB';
                    T.Add('set in OnPreDataItem');
                end;
            end;

            trigger OnAfterGetRecord()
            begin
                T.Add('OnAfterGetRecord');
                if Number = 1 then
                    if T.Is('set OnAfterGetRecord') then begin
                        CurrReport.FormatRegion := 'en-GB';
                        T.Add('set in OnAfterGetRecord');
                    end;
            end;

            trigger OnPostDataItem()
            begin
                T.Add('OnPostDataItem');
                if T.Is('set OnPostDataItem') then begin
                    CurrReport.FormatRegion := 'en-GB';
                    T.Add('set in OnPostDataItem');
                end;
            end;
        }
    }

    trigger OnInitReport()
    begin
        T.Add('OnInitReport');
    end;

    trigger OnPreReport()
    begin
        T.Add('OnPreReport');
        if T.Is('set OnPreReport') then begin
            CurrReport.FormatRegion := 'en-GB';
            T.Add('set in OnPreReport');
        end;
        case true of
            T.Is('region'), T.Is('region settings'):
                begin
                    CurrReport.FormatRegion := T.WantedRegion();
                    if T.Is('region settings') then
                        Error('%1', T.Settings());
                    Error('%1', T.Patterns());
                end;
            T.Is('procedure'):
                begin
                    SetInProcedure();
                    T.Add('after the procedure');
                end;
            T.Is('twice'):
                begin
                    CurrReport.FormatRegion := 'en-GB';
                    T.Add('en-GB');
                    CurrReport.FormatRegion := 'fr-FR';
                    T.Add('fr-FR');
                    CurrReport.FormatRegion := 'en-US';
                    T.Add('en-US');
                end;
            T.Is('language'):
                begin
                    CurrReport.Language := 2057;
                    T.Add('Language 2057');
                    CurrReport.FormatRegion := 'en-GB';
                    T.Add('en-GB after it');
                end;
            T.Is('culture in procedure'):
                begin
                    T.SetCulture('ja-JP');
                    T.Add('after the procedure');
                end;
            T.Is('nested'):
                begin
                    Report.Run(Report::"DOT ReportCulture Inner", false);
                    T.Add('after the inner report');
                end;
            T.Is('nested after setter'):
                begin
                    CurrReport.FormatRegion := 'en-GB';
                    Report.Run(Report::"DOT ReportCulture Inner", false);
                    T.Add('after the inner report');
                end;
        end;
    end;

    trigger OnPostReport()
    begin
        T.Add('OnPostReport');
    end;

    local procedure SetInProcedure()
    begin
        CurrReport.FormatRegion := 'en-GB';
        T.Add('in the procedure');
    end;

    var
        T: Codeunit "DOT ReportCulture Text";
}

// The same triggers in a report extension, and those of `modify`.
reportextension 99437 "DOT ReportCulture Ext" extends "DOT ReportCulture Plain"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforeAfterGetRecord()
            begin
                T2.Add('ext OnBeforeAfterGetRecord');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                T2.Add('ext OnAfterAfterGetRecord');
            end;
        }
        add(Row)
        {
            column(ExtCulture; T2.Column()) { }
        }
    }

    trigger OnPreReport()
    begin
        T2.Add('ext OnPreReport');
    end;

    trigger OnPostReport()
    begin
        T2.Add('ext OnPostReport');
    end;

    var
        T2: Codeunit "DOT ReportCulture Text";
}

report 99433 "DOT ReportCulture Inner"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnInitReport()
    begin
        T.Add('inner OnInitReport');
    end;

    trigger OnPreReport()
    begin
        T.Add('inner OnPreReport');
        CurrReport.FormatRegion := 'fr-FR';
        T.Add('inner fr-FR');
    end;

    trigger OnPostReport()
    begin
        T.Add('inner OnPostReport');
    end;

    var
        T: Codeunit "DOT ReportCulture Text";
}

codeunit 99435 "DOT ReportCulture Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        T: Codeunit "DOT ReportCulture Text";

    local procedure RunBoth(Mode: Text; var Obs: Codeunit "Probe Observer")
    begin
        T.Start(Mode, '');
        Report.Run(Report::"DOT ReportCulture De", false);
        T.Add('after');
        Obs.Observe('de-DE', T.Take());
        T.Start(Mode, '');
        Report.Run(Report::"DOT ReportCulture None", false);
        T.Add('after');
        Obs.Observe('none', T.Take());
    end;

    // The culture's name, and its texts as an observation of their own. The texts of most regions are recorded, not asserted: they come
    // from the culture data of the server.
    local procedure ObserveRegion(Mode: Text; Region: Text; var Obs: Codeunit "Probe Observer")
    var
        Texts: Text;
    begin
        T.Start(Mode, Region);
        ClearLastError();
        asserterror Report.Run(Report::"DOT ReportCulture None", false);
        Texts := GetLastErrorText();
        Obs.Observe(Region, CopyStr(Texts, 1, StrPos(Texts, ' ') - 1));
        Obs.Observe(Region + ' texts', Texts);
        if not (Region in ['de-DE', 'en-GB', 'en-US']) then
            Obs.Ignore(Region + ' texts');
    end;

    [Test]
    procedure ReportCulture_Triggers()
    var
        Obs: Codeunit "Probe Observer";
    begin
        RunBoth('triggers', Obs);
        Obs.Expect('de-DE', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Expect('none', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnPostDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnPostReport: en-US 1234.5 1/15/2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_SetterInOnPreReport()
    var
        Obs: Codeunit "Probe Observer";
    begin
        RunBoth('set OnPreReport', Obs);
        Obs.Expect('de-DE', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | set in OnPreReport: en-GB 1234.5 15/01/2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Expect('none', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: en-US 1234.5 1/15/2023 ui=en-US | set in OnPreReport: en-GB 1234.5 15/01/2023 ui=en-US | OnPreDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnPostDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnPostReport: en-US 1234.5 1/15/2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_SetterInOnPreDataItem()
    var
        Obs: Codeunit "Probe Observer";
    begin
        RunBoth('set OnPreDataItem', Obs);
        Obs.Expect('de-DE', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | set in OnPreDataItem: en-GB 1234.5 15/01/2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Expect('none', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreDataItem: en-US 1234.5 1/15/2023 ui=en-US | set in OnPreDataItem: en-GB 1234.5 15/01/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnPostDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnPostReport: en-US 1234.5 1/15/2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_SetterInOnAfterGetRecord()
    var
        Obs: Codeunit "Probe Observer";
    begin
        RunBoth('set OnAfterGetRecord', Obs);
        Obs.Expect('de-DE', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | set in OnAfterGetRecord: en-GB 1234.5 15/01/2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Expect('none', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | set in OnAfterGetRecord: en-GB 1234.5 15/01/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnPostDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnPostReport: en-US 1234.5 1/15/2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_SetterInOnPostDataItem()
    var
        Obs: Codeunit "Probe Observer";
    begin
        RunBoth('set OnPostDataItem', Obs);
        Obs.Expect('de-DE', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | set in OnPostDataItem: en-GB 1234.5 15/01/2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Expect('none', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnPostDataItem: en-US 1234.5 1/15/2023 ui=en-US | set in OnPostDataItem: en-GB 1234.5 15/01/2023 ui=en-US | OnPostReport: en-US 1234.5 1/15/2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_SetterInProcedure()
    var
        Obs: Codeunit "Probe Observer";
    begin
        RunBoth('procedure', Obs);
        Obs.Expect('de-DE', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | in the procedure: en-GB 1234.5 15/01/2023 ui=en-US | after the procedure: de-DE 1234,5 15.01.2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Expect('none', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: en-US 1234.5 1/15/2023 ui=en-US | in the procedure: en-GB 1234.5 15/01/2023 ui=en-US | after the procedure: en-US 1234.5 1/15/2023 ui=en-US | OnPreDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnPostDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnPostReport: en-US 1234.5 1/15/2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_SetterTwice()
    var
        Obs: Codeunit "Probe Observer";
    begin
        RunBoth('twice', Obs);
        Obs.Expect('de-DE', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | en-GB: en-GB 1234.5 15/01/2023 ui=en-US | fr-FR: fr-FR 1234,5 15/01/2023 ui=en-US | en-US: en-US 1234.5 1/15/2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Expect('none', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: en-US 1234.5 1/15/2023 ui=en-US | en-GB: en-GB 1234.5 15/01/2023 ui=en-US | fr-FR: fr-FR 1234,5 15/01/2023 ui=en-US | en-US: en-US 1234.5 1/15/2023 ui=en-US | OnPreDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnPostDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnPostReport: en-US 1234.5 1/15/2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_LanguageThenSetter()
    var
        Obs: Codeunit "Probe Observer";
    begin
        RunBoth('language', Obs);
        Obs.Expect('de-DE', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | Language 2057: de-DE 1234,5 15.01.2023 ui=en-US | en-GB after it: en-GB 1234.5 15/01/2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Expect('none', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: en-US 1234.5 1/15/2023 ui=en-US | Language 2057: en-US 1234.5 1/15/2023 ui=en-US | en-GB after it: en-GB 1234.5 15/01/2023 ui=en-US | OnPreDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnPostDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnPostReport: en-US 1234.5 1/15/2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_NestedReport()
    var
        Obs: Codeunit "Probe Observer";
    begin
        RunBoth('nested', Obs);
        Obs.Expect('de-DE', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | inner OnInitReport: de-DE 1234,5 15.01.2023 ui=en-US | inner OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | inner fr-FR: fr-FR 1234,5 15/01/2023 ui=en-US | inner OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US | after the inner report: de-DE 1234,5 15.01.2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Expect('none', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: en-US 1234.5 1/15/2023 ui=en-US | inner OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | inner OnPreReport: en-US 1234.5 1/15/2023 ui=en-US | inner fr-FR: fr-FR 1234,5 15/01/2023 ui=en-US | inner OnPostReport: en-US 1234.5 1/15/2023 ui=en-US | after the inner report: en-US 1234.5 1/15/2023 ui=en-US | OnPreDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnPostDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnPostReport: en-US 1234.5 1/15/2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_NestedReportAfterSetter()
    var
        Obs: Codeunit "Probe Observer";
    begin
        RunBoth('nested after setter', Obs);
        Obs.Expect('de-DE', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | inner OnInitReport: en-GB 1234.5 15/01/2023 ui=en-US | inner OnPreReport: en-GB 1234.5 15/01/2023 ui=en-US | inner fr-FR: fr-FR 1234,5 15/01/2023 ui=en-US | inner OnPostReport: en-GB 1234.5 15/01/2023 ui=en-US | after the inner report: en-GB 1234.5 15/01/2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Expect('none', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: en-US 1234.5 1/15/2023 ui=en-US | inner OnInitReport: en-GB 1234.5 15/01/2023 ui=en-US | inner OnPreReport: en-GB 1234.5 15/01/2023 ui=en-US | inner fr-FR: fr-FR 1234,5 15/01/2023 ui=en-US | inner OnPostReport: en-GB 1234.5 15/01/2023 ui=en-US | after the inner report: en-GB 1234.5 15/01/2023 ui=en-US | OnPreDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnPostDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnPostReport: en-US 1234.5 1/15/2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_Regions()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveRegion('region', 'de-DE', Obs);
        ObserveRegion('region', 'en-GB', Obs);
        ObserveRegion('region', 'en-AU', Obs);
        ObserveRegion('region', 'en-US', Obs);
        ObserveRegion('region', 'fr-FR', Obs);
        ObserveRegion('region', 'de-CH', Obs);
        ObserveRegion('region', 'de-AT', Obs);
        ObserveRegion('region', 'ja-JP', Obs);
        ObserveRegion('region', 'es-ES', Obs);
        ObserveRegion('region', 'da-DK', Obs);
        ObserveRegion('region', 'nl-NL', Obs);
        ObserveRegion('region', 'it-IT', Obs);
        ObserveRegion('region', 'sv-SE', Obs);
        ObserveRegion('region', 'nb-NO', Obs);
        ObserveRegion('region', 'pt-BR', Obs);
        Obs.Expect('de-DE', 'de-DE');
        Obs.Expect('de-DE texts', 'de-DE [-1.234.567,5] [15.01.2023 15:04:05] [15:04] [Sonntag, 15. Januar 2023]');
        Obs.Expect('en-GB', 'en-GB');
        Obs.Expect('en-GB texts', 'en-GB [-1,234,567.5] [15/01/2023 15:04:05] [15:04] [15 January 2023]');
        Obs.Expect('en-AU', 'en-AU');
        // recorded: en-AU [-1,234,567.5] [15/1/2023 3:04:05 pm] [3:04 pm] [Sunday 15 January 2023]
        Obs.Expect('en-US', 'en-US');
        Obs.Expect('en-US texts', 'en-US [-1,234,567.5] [1/15/2023 3:04:05 PM] [3:04 PM] [Sunday, January 15, 2023]');
        Obs.Expect('fr-FR', 'fr-FR');
        // recorded: fr-FR [-1<U+00A0>234<U+00A0>567,5] [15/01/2023 15:04:05] [15:04] [dimanche 15 janvier 2023]
        Obs.Expect('de-CH', 'de-CH');
        // recorded: de-CH [-1<U+2019>234<U+2019>567.5] [15.01.2023 15:04:05] [15:04] [Sonntag, 15. Januar 2023]
        Obs.Expect('de-AT', 'de-AT');
        // recorded: de-AT [-1<U+00A0>234<U+00A0>567,5] [15.01.2023 15:04:05] [15:04] [Sonntag, 15. J<U+00E4>nner 2023]
        Obs.Expect('ja-JP', 'ja-JP');
        // recorded: ja-JP [-1,234,567.5] [2023/01/15 15:04:05] [15:04] [2023<U+5E74>1<U+6708>15<U+65E5><U+65E5><U+66DC><U+65E5>]
        Obs.Expect('es-ES', 'es-ES');
        // recorded: es-ES [-1.234.567,5] [15/01/2023 15:04:05] [15:04] [domingo, 15 de enero de 2023]
        Obs.Expect('da-DK', 'da-DK');
        // recorded: da-DK [-1.234.567,5] [15-01-2023 15:04:05] [15:04] [s<U+00F8>ndag den 15. januar 2023]
        Obs.Expect('nl-NL', 'nl-NL');
        // recorded: nl-NL [-1.234.567,5] [15-1-2023 15:04:05] [15:04] [zondag 15 januari 2023]
        Obs.Expect('it-IT', 'it-IT');
        // recorded: it-IT [-1.234.567,5] [15/01/2023 15:04:05] [15:04] [domenica 15 gennaio 2023]
        Obs.Expect('sv-SE', 'sv-SE');
        // recorded: sv-SE [-1<U+00A0>234<U+00A0>567,5] [2023-01-15 15:04:05] [15:04] [den 15 januari 2023]
        Obs.Expect('nb-NO', 'nb-NO');
        // recorded: nb-NO [-1<U+00A0>234<U+00A0>567,5] [15.01.2023 15:04:05] [15:04] [s<U+00F8>ndag 15. januar 2023]
        Obs.Expect('pt-BR', 'pt-BR');
        // recorded: pt-BR [-1.234.567,5] [15/01/2023 15:04:05] [15:04] [domingo, 15 de janeiro de 2023]
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_RegionSettings()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveRegion('region settings', 'de-DE', Obs);
        ObserveRegion('region settings', 'en-GB', Obs);
        ObserveRegion('region settings', 'en-AU', Obs);
        ObserveRegion('region settings', 'en-US', Obs);
        ObserveRegion('region settings', 'fr-FR', Obs);
        ObserveRegion('region settings', 'de-CH', Obs);
        ObserveRegion('region settings', 'de-AT', Obs);
        ObserveRegion('region settings', 'ja-JP', Obs);
        ObserveRegion('region settings', 'es-ES', Obs);
        ObserveRegion('region settings', 'da-DK', Obs);
        ObserveRegion('region settings', 'nl-NL', Obs);
        ObserveRegion('region settings', 'it-IT', Obs);
        ObserveRegion('region settings', 'sv-SE', Obs);
        ObserveRegion('region settings', 'nb-NO', Obs);
        ObserveRegion('region settings', 'pt-BR', Obs);
        Obs.Expect('de-DE', 'de-DE');
        Obs.Expect('de-DE texts', 'de-DE [dd.MM.yyyy] [dddd, d. MMMM yyyy] [HH:mm] [HH:mm:ss] [d. MMMM] [MMMM yyyy] [,] [.] [.] [.] [-] [<U+20AC>]');
        Obs.Expect('en-GB', 'en-GB');
        Obs.Expect('en-GB texts', 'en-GB [dd/MM/yyyy] [dd MMMM yyyy] [HH:mm] [HH:mm:ss] [d MMMM] [MMMM yyyy] [.] [,] [,] [,] [-] [<U+00A3>]');
        Obs.Expect('en-AU', 'en-AU');
        // recorded: en-AU [d/M/yyyy] [dddd d MMMM yyyy] [h:mm tt] [h:mm:ss tt] [d MMMM] [MMMM yyyy] [.] [,] [,] [,] [-] [$]
        Obs.Expect('en-US', 'en-US');
        Obs.Expect('en-US texts', 'en-US [M/d/yyyy] [dddd, MMMM d, yyyy] [h:mm tt] [h:mm:ss tt] [MMMM d] [MMMM yyyy] [.] [,] [,] [,] [-] [$]');
        Obs.Expect('fr-FR', 'fr-FR');
        // recorded: fr-FR [dd/MM/yyyy] [dddd d MMMM yyyy] [HH:mm] [HH:mm:ss] [d MMMM] [MMMM yyyy] [,] [<U+00A0>] [<U+202F>] [<U+202F>] [-] [<U+20AC>]
        Obs.Expect('de-CH', 'de-CH');
        // recorded: de-CH [dd.MM.yyyy] [dddd, d. MMMM yyyy] [HH:mm] [HH:mm:ss] [d. MMMM] [MMMM yyyy] [.] [<U+2019>] [<U+2019>] [<U+2019>] [-] [CHF]
        Obs.Expect('de-AT', 'de-AT');
        // recorded: de-AT [dd.MM.yyyy] [dddd, d. MMMM yyyy] [HH:mm] [HH:mm:ss] [d. MMMM] [MMMM yyyy] [,] [<U+00A0>] [.] [<U+00A0>] [-] [<U+20AC>]
        Obs.Expect('ja-JP', 'ja-JP');
        // recorded: ja-JP [yyyy/MM/dd] [yyyy<U+5E74>M<U+6708>d<U+65E5>dddd] [H:mm] [H:mm:ss] [M<U+6708>d<U+65E5>] [yyyy<U+5E74>M<U+6708>] [.] [,] [,] [,] [-] [<U+FFE5>]
        Obs.Expect('es-ES', 'es-ES');
        // recorded: es-ES [dd/MM/yyyy] [dddd, d 'de' MMMM 'de' yyyy] [H:mm] [H:mm:ss] [d 'de' MMMM] [MMMM 'de' yyyy] [,] [.] [.] [.] [-] [<U+20AC>]
        Obs.Expect('da-DK', 'da-DK');
        // recorded: da-DK [dd-MM-yyyy] [dddd 'den' d. MMMM yyyy] [HH:mm] [HH:mm:ss] [d. MMMM] [MMMM yyyy] [,] [.] [.] [.] [-] [kr.]
        Obs.Expect('nl-NL', 'nl-NL');
        // recorded: nl-NL [d-M-yyyy] [dddd d MMMM yyyy] [HH:mm] [HH:mm:ss] [d MMMM] [MMMM yyyy] [,] [.] [.] [.] [-] [<U+20AC>]
        Obs.Expect('it-IT', 'it-IT');
        // recorded: it-IT [dd/MM/yyyy] [dddd d MMMM yyyy] [HH:mm] [HH:mm:ss] [d MMMM] [MMMM yyyy] [,] [.] [.] [.] [-] [<U+20AC>]
        Obs.Expect('sv-SE', 'sv-SE');
        // recorded: sv-SE [yyyy-MM-dd] ['den 'd MMMM yyyy] [HH:mm] [HH:mm:ss] [d MMMM] [MMMM yyyy] [,] [<U+00A0>] [<U+00A0>] [<U+00A0>] [-] [kr]
        Obs.Expect('nb-NO', 'nb-NO');
        // recorded: nb-NO [dd.MM.yyyy] [dddd d. MMMM yyyy] [HH:mm] [HH:mm:ss] [d. MMMM] [MMMM yyyy] [,] [<U+00A0>] [<U+00A0>] [<U+00A0>] [-] [kr]
        Obs.Expect('pt-BR', 'pt-BR');
        // recorded: pt-BR [dd/MM/yyyy] [dddd, d 'de' MMMM 'de' yyyy] [HH:mm] [HH:mm:ss] [d 'de' MMMM] [MMMM 'de' yyyy] [,] [.] [.] [.] [-] [R$]
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_Starts()
    var
        Obs: Codeunit "Probe Observer";
        De: Report "DOT ReportCulture De";
    begin
        T.Start('triggers', '');
        Report.RunModal(Report::"DOT ReportCulture De", false);
        Obs.Observe('RunModal', T.Take());
        T.Start('triggers', '');
        Report.Execute(Report::"DOT ReportCulture De", '');
        Obs.Observe('Execute', T.Take());
        T.Start('triggers', '');
        De.UseRequestPage(false);
        De.Run();
        Obs.Observe('variable Run', T.Take());
        T.Start('triggers', '');
        De.RunModal();
        Obs.Observe('variable RunModal', T.Take());
        T.Start('', '');
        T.Add('after');
        Obs.Observe('after', T.Take());
        Obs.Expect('RunModal', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US');
        Obs.Expect('Execute', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US');
        Obs.Expect('variable Run', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US');
        Obs.Expect('variable RunModal', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US');
        Obs.Expect('after', 'after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_SaveAsXml()
    var
        Obs: Codeunit "Probe Observer";
        Sheet: Report "DOT ReportCulture Sheet";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        T.Start('triggers', '');
        Report.SaveAs(Report::"DOT ReportCulture Sheet", '', ReportFormat::Xml, OutStr);
        Obs.Observe('static', T.Take());
        T.Start('set OnPreReport', '');
        Report.SaveAs(Report::"DOT ReportCulture Sheet", '', ReportFormat::Xml, OutStr);
        Obs.Observe('static, setter', T.Take());
        T.Start('triggers', '');
        Sheet.SaveAs('', ReportFormat::Xml, OutStr);
        Obs.Observe('variable', T.Take());
        T.Start('triggers', '');
        Report.SaveAs(Report::"DOT ReportCulture Plain", '', ReportFormat::Xml, OutStr);
        Obs.Observe('no property', T.Take());
        T.Start('set OnPreReport', '');
        Report.SaveAs(Report::"DOT ReportCulture Plain", '', ReportFormat::Xml, OutStr);
        Obs.Observe('no property, setter', T.Take());
        T.Start('', '');
        T.Add('after');
        Obs.Observe('after', T.Take());
        Obs.Expect('static', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | column: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | column: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US');
        Obs.Expect('static, setter', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | set in OnPreReport: en-GB 1234.5 15/01/2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | column: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | column: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US');
        Obs.Expect('variable', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | column: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | column: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US');
        Obs.Expect('no property', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: en-US 1234.5 1/15/2023 ui=en-US | ext OnPreReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreDataItem: en-US 1234.5 1/15/2023 ui=en-US | ext OnBeforeAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | ext OnAfterAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | column: en-US 1234.5 1/15/2023 ui=en-US | column: en-US 1234.5 1/15/2023 ui=en-US | ext OnBeforeAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | ext OnAfterAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | column: en-US 1234.5 1/15/2023 ui=en-US | column: en-US 1234.5 1/15/2023 ui=en-US | OnPostDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnPostReport: en-US 1234.5 1/15/2023 ui=en-US | ext OnPostReport: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Expect('no property, setter', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: en-US 1234.5 1/15/2023 ui=en-US | set in OnPreReport: en-GB 1234.5 15/01/2023 ui=en-US | ext OnPreReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreDataItem: en-US 1234.5 1/15/2023 ui=en-US | ext OnBeforeAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | ext OnAfterAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | column: en-US 1234.5 1/15/2023 ui=en-US | column: en-US 1234.5 1/15/2023 ui=en-US | ext OnBeforeAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | ext OnAfterAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | column: en-US 1234.5 1/15/2023 ui=en-US | column: en-US 1234.5 1/15/2023 ui=en-US | OnPostDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnPostReport: en-US 1234.5 1/15/2023 ui=en-US | ext OnPostReport: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Expect('after', 'after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_CultureSetInTest()
    var
        Obs: Codeunit "Probe Observer";
        Culture: DotNet LtRcCulture;
        New: DotNet LtRcCulture;
        Old: DotNet LtRcCulture;
    begin
        Old := Culture.CurrentCulture;
        New := Culture.GetCultureInfo('en-GB');
        Culture.CurrentCulture := New;
        T.Start('', '');
        T.Add('set');
        Obs.Observe('set', T.Take());
        RunBoth('triggers', Obs);
        Culture.CurrentCulture := Old;
        Obs.Expect('set', 'set: en-GB 1234.5 15/01/2023 ui=en-US');
        Obs.Expect('de-DE', 'OnInitReport: en-GB 1234.5 15/01/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US | after: en-GB 1234.5 15/01/2023 ui=en-US');
        Obs.Expect('none', 'OnInitReport: en-GB 1234.5 15/01/2023 ui=en-US | OnPreReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnPostDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnPostReport: en-US 1234.5 1/15/2023 ui=en-US | after: en-GB 1234.5 15/01/2023 ui=en-US');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_SaveAsXml_RegionOfTheVariable()
    var
        Obs: Codeunit "Probe Observer";
        Plain: Report "DOT ReportCulture Plain";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        T.Start('triggers', '');
        Plain.FormatRegion := 'de-DE';
        Plain.SaveAs('', ReportFormat::Xml, OutStr);
        Obs.Observe('no property, variable de-DE', T.Take());
        Obs.Expect('no property, variable de-DE', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | ext OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | ext OnBeforeAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | ext OnAfterAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | column: de-DE 1234,5 15.01.2023 ui=en-US | column: de-DE 1234,5 15.01.2023 ui=en-US | ext OnBeforeAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | ext OnAfterAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | column: de-DE 1234,5 15.01.2023 ui=en-US | column: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US | ext OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_SaveAsXml_VariableRegionReplacesTheProperty()
    var
        Obs: Codeunit "Probe Observer";
        Sheet: Report "DOT ReportCulture Sheet";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        T.Start('triggers', '');
        Sheet.FormatRegion := 'en-GB';
        Sheet.SaveAs('', ReportFormat::Xml, OutStr);
        Obs.Observe('variable, en-GB', T.Take());
        Obs.Expect('variable, en-GB', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: en-GB 1234.5 15/01/2023 ui=en-US | OnPreDataItem: en-GB 1234.5 15/01/2023 ui=en-US | OnAfterGetRecord: en-GB 1234.5 15/01/2023 ui=en-US | column: en-GB 1234.5 15/01/2023 ui=en-US | OnAfterGetRecord: en-GB 1234.5 15/01/2023 ui=en-US | column: en-GB 1234.5 15/01/2023 ui=en-US | OnPostDataItem: en-GB 1234.5 15/01/2023 ui=en-US | OnPostReport: en-GB 1234.5 15/01/2023 ui=en-US');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_GlobalLanguage()
    var
        Obs: Codeunit "Probe Observer";
        Before: Integer;
    begin
        Before := GlobalLanguage();
        GlobalLanguage(1036);
        RunBoth('triggers', Obs);
        GlobalLanguage(Before);
        Obs.Expect('de-DE', 'OnInitReport: en-US 1234.5 1/15/2023 ui=fr-FR | OnPreReport: de-DE 1234,5 15.01.2023 ui=fr-FR | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=fr-FR | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=fr-FR | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=fr-FR | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=fr-FR | OnPostReport: de-DE 1234,5 15.01.2023 ui=fr-FR | after: en-US 1234.5 1/15/2023 ui=fr-FR');
        Obs.Expect('none', 'OnInitReport: en-US 1234.5 1/15/2023 ui=fr-FR | OnPreReport: en-US 1234.5 1/15/2023 ui=fr-FR | OnPreDataItem: en-US 1234.5 1/15/2023 ui=fr-FR | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=fr-FR | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=fr-FR | OnPostDataItem: en-US 1234.5 1/15/2023 ui=fr-FR | OnPostReport: en-US 1234.5 1/15/2023 ui=fr-FR | after: en-US 1234.5 1/15/2023 ui=fr-FR');
        Obs.Verify();
    end;

    [Test]
    procedure ReportCulture_CultureSetInCalledProcedure()
    var
        Obs: Codeunit "Probe Observer";
    begin
        RunBoth('culture in procedure', Obs);
        Obs.Expect('de-DE', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: de-DE 1234,5 15.01.2023 ui=en-US | in procedure: ja-JP 1234.5 2023/01/15 ui=en-US | after the procedure: de-DE 1234,5 15.01.2023 ui=en-US | OnPreDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnAfterGetRecord: de-DE 1234,5 15.01.2023 ui=en-US | OnPostDataItem: de-DE 1234,5 15.01.2023 ui=en-US | OnPostReport: de-DE 1234,5 15.01.2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Expect('none', 'OnInitReport: en-US 1234.5 1/15/2023 ui=en-US | OnPreReport: en-US 1234.5 1/15/2023 ui=en-US | in procedure: ja-JP 1234.5 2023/01/15 ui=en-US | after the procedure: en-US 1234.5 1/15/2023 ui=en-US | OnPreDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnAfterGetRecord: en-US 1234.5 1/15/2023 ui=en-US | OnPostDataItem: en-US 1234.5 1/15/2023 ui=en-US | OnPostReport: en-US 1234.5 1/15/2023 ui=en-US | after: en-US 1234.5 1/15/2023 ui=en-US');
        Obs.Verify();
    end;
}
